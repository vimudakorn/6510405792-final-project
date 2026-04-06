"""Dataset ingestion API routes (raw parquet uploads)."""

from __future__ import annotations

import logging
import re
from pathlib import Path
from typing import Optional, List, Dict

from fastapi import APIRouter, BackgroundTasks, File, Header, HTTPException, Query, UploadFile

from app.services.raw_dataset import RawDataset
from app.config import settings
from app.services.model_trainer import ModelTrainer


logger = logging.getLogger(__name__)

router = APIRouter(prefix="/api/v1/data", tags=["data"])

_FILENAME_RE = re.compile(
    r"^raw_(orders|order_items|users|menus|stores)_(\d{8}_\d{6})\.parquet$"
)


def _parse_auto_train(
    auto_train_query: Optional[bool],
    x_auto_train: Optional[str],
) -> bool:
    if auto_train_query is not None:
        return bool(auto_train_query)
    if x_auto_train is None:
        return True
    v = x_auto_train.strip().lower()
    if v in ("1", "true", "t", "yes", "y", "on"):
        return True
    if v in ("0", "false", "f", "no", "n", "off"):
        return False
    # Unknown header value -> default true (don't break ingestion).
    return True


def _trigger_training(timestamp: str) -> None:
    """
    Background training hook. Uses parquet snapshot for this timestamp only.
    """
    trainer = ModelTrainer()
    logger.info("Auto-training triggered for dataset timestamp=%s", timestamp)
    trainer.train_menu_model(dataset_timestamp=timestamp)
    trainer.train_restaurant_model(dataset_timestamp=timestamp)


def _run_training_sync(timestamp: str) -> None:
    """
    Run training synchronously using only the parquet snapshot for this timestamp.
    Raises with message on failure so caller can return 5xx.
    """
    trainer = ModelTrainer()
    logger.info("Training (sync) for dataset timestamp=%s", timestamp)
    menu_result = trainer.train_menu_model(dataset_timestamp=timestamp)
    if menu_result.get("status") == "error":
        raise RuntimeError(f"menu model: {menu_result.get('message', 'unknown')}")
    restaurant_result = trainer.train_restaurant_model(dataset_timestamp=timestamp)
    if restaurant_result.get("status") == "error":
        raise RuntimeError(f"restaurant model: {restaurant_result.get('message', 'unknown')}")

def _save_and_register(raw_dataset: RawDataset, file: UploadFile) -> Dict[str, str]:
    if not file.filename:
        raise HTTPException(status_code=400, detail="missing filename")

    m = _FILENAME_RE.match(Path(file.filename).name)
    if not m:
        raise HTTPException(
            status_code=400,
            detail=(
                "invalid filename. expected raw_<type>_<YYYYMMDD_HHMMSS>.parquet "
                "where type is one of: orders, order_items, users, menus, stores"
            ),
        )

    dataset_type = m.group(1)
    timestamp = m.group(2)

    dataset_dir = settings.INGESTED_DATA_DIR / timestamp
    dataset_dir.mkdir(parents=True, exist_ok=True)

    # Note: UploadFile.read() is async; we only call this helper from async endpoints.
    return {"dataset_type": dataset_type, "timestamp": timestamp, "out_dir": str(dataset_dir)}


@router.post("/upload")
async def upload_dataset_file(
    background_tasks: BackgroundTasks,
    file: UploadFile = File(...),
    auto_train: Optional[bool] = Query(default=None),
    x_auto_train: Optional[str] = Header(default=None, alias="X-Auto-Train"),
):
    """
    Upload a single raw parquet dataset file (one per request).
    Go will call this endpoint 5 times per timestamp (orders, order_items, users, menus, stores).
    """
    raw_dataset = RawDataset()
    meta = _save_and_register(raw_dataset, file)
    dataset_type = meta["dataset_type"]
    timestamp = meta["timestamp"]
    auto_train_effective = _parse_auto_train(auto_train, x_auto_train)

    data = await file.read()
    if not data:
        raise HTTPException(status_code=400, detail="empty file")

    out_path = Path(meta["out_dir"]) / Path(file.filename).name
    out_path.write_bytes(data)

    status = raw_dataset.register_file(timestamp, dataset_type, out_path.name)

    # Keep only this dataset; remove older raw datasets so training always uses latest.
    if not status.missing_types:
        raw_dataset.delete_other_timestamps(timestamp)

    triggered_train = False
    if auto_train_effective and not status.missing_types and not status.train_triggered:
        if raw_dataset.acquire_train_lock(timestamp):
            raw_dataset.mark_train_triggered(timestamp)
            background_tasks.add_task(_trigger_training, timestamp)
            triggered_train = True

    return {
        "status": "ok",
        "dataset_timestamp": timestamp,
        "received_type": dataset_type,
        "missing_types": sorted(status.missing_types),
        "auto_train": auto_train_effective,
        "triggered_train": triggered_train,
    }


@router.post("/upload/batch")
async def upload_dataset_batch(
    background_tasks: BackgroundTasks,
    file: List[UploadFile] = File(...),
    auto_train: Optional[bool] = Query(default=None),
    x_auto_train: Optional[str] = Header(default=None, alias="X-Auto-Train"),
):
    """
    Upload a full dataset set in ONE request (recommended for Go integration).

    Send 5 files as repeated multipart fields named `file`.
    All filenames must share the same timestamp.
    """
    if not file:
        raise HTTPException(status_code=400, detail="no files provided")

    raw_dataset = RawDataset()
    auto_train_effective = _parse_auto_train(auto_train, x_auto_train)

    # Validate all filenames first + ensure same timestamp.
    parsed = []
    timestamps = set()
    for f in file:
        meta = _save_and_register(raw_dataset, f)
        timestamps.add(meta["timestamp"])
        parsed.append((f, meta))

    if len(timestamps) != 1:
        raise HTTPException(status_code=400, detail=f"files must share same timestamp, got: {sorted(timestamps)}")

    timestamp = next(iter(timestamps))

    # Save all files and register.
    received_types = set()
    for f, meta in parsed:
        data = await f.read()
        if not data:
            raise HTTPException(status_code=400, detail=f"empty file: {f.filename}")
        out_path = Path(meta["out_dir"]) / Path(f.filename).name
        out_path.write_bytes(data)
        raw_dataset.register_file(timestamp, meta["dataset_type"], out_path.name)
        received_types.add(meta["dataset_type"])

    status = raw_dataset.get_status(timestamp)
    # Keep only this dataset; remove older raw datasets so training always uses latest.
    if not status.missing_types:
        raw_dataset.delete_other_timestamps(timestamp)

    triggered_train = False
    if auto_train_effective and not status.missing_types and not status.train_triggered:
        if raw_dataset.acquire_train_lock(timestamp):
            raw_dataset.mark_train_triggered(timestamp)
            try:
                _run_training_sync(timestamp)
                triggered_train = True
            except Exception as e:
                logger.exception("Training failed after upload")
                raise HTTPException(
                    status_code=503,
                    detail=f"upload ok, training failed: {str(e)}",
                ) from e

    return {
        "status": "ok",
        "dataset_timestamp": timestamp,
        "received_types": sorted(received_types),
        "missing_types": sorted(status.missing_types),
        "auto_train": auto_train_effective,
        "triggered_train": triggered_train,
    }

