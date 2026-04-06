"""Registry for raw parquet dataset uploads (orders, order_items, users, menus, stores)."""

from __future__ import annotations

import json
import logging
import os
import shutil
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Dict, List, Optional, Set, Tuple

logger = logging.getLogger(__name__)

from app.config import settings


REQUIRED_DATASET_TYPES: Tuple[str, ...] = ("orders", "order_items", "users", "menus", "stores")


def _utc_now_iso() -> str:
    return datetime.now(timezone.utc).isoformat()


@dataclass(frozen=True)
class RawDatasetStatus:
    timestamp: str
    received_types: Set[str]
    missing_types: Set[str]
    train_triggered: bool


class RawDataset:
    """
    Keeps uploaded raw parquet files under:
      data/ingested/<timestamp>/<filename>
    and tracks completeness via a small JSON manifest.
    """

    def __init__(
        self,
        ingested_dir: Path = settings.INGESTED_DATA_DIR,
        manifest_path: Path = settings.DATASET_MANIFEST_PATH,
    ):
        self.ingested_dir = ingested_dir
        self.manifest_path = manifest_path

    def _load_manifest(self) -> Dict:
        if not self.manifest_path.exists():
            return {"datasets": {}}
        try:
            return json.loads(self.manifest_path.read_text(encoding="utf-8"))
        except Exception:
            # Corrupt manifest shouldn't brick the service; start fresh.
            return {"datasets": {}}

    def _save_manifest(self, manifest: Dict) -> None:
        self.ingested_dir.mkdir(parents=True, exist_ok=True)
        self.manifest_path.write_text(json.dumps(manifest, indent=2, sort_keys=True), encoding="utf-8")

    def dataset_dir(self, timestamp: str) -> Path:
        return self.ingested_dir / timestamp

    def register_file(self, timestamp: str, dataset_type: str, filename: str) -> RawDatasetStatus:
        if dataset_type not in REQUIRED_DATASET_TYPES:
            raise ValueError(f"unknown dataset_type: {dataset_type}")

        manifest = self._load_manifest()
        datasets = manifest.setdefault("datasets", {})
        ds = datasets.setdefault(timestamp, {})
        files = ds.setdefault("files", {})
        files[dataset_type] = filename
        ds["updated_at"] = _utc_now_iso()
        ds.setdefault("created_at", ds["updated_at"])
        ds.setdefault("train_triggered", False)

        self._save_manifest(manifest)
        return self.get_status(timestamp)

    def mark_train_triggered(self, timestamp: str) -> None:
        manifest = self._load_manifest()
        ds = manifest.setdefault("datasets", {}).setdefault(timestamp, {})
        ds["train_triggered"] = True
        ds["train_triggered_at"] = _utc_now_iso()
        self._save_manifest(manifest)

    def get_status(self, timestamp: str) -> RawDatasetStatus:
        manifest = self._load_manifest()
        ds = manifest.get("datasets", {}).get(timestamp, {})
        files = ds.get("files", {}) or {}
        received = set(files.keys())
        missing = set(REQUIRED_DATASET_TYPES) - received
        return RawDatasetStatus(
            timestamp=timestamp,
            received_types=received,
            missing_types=missing,
            train_triggered=bool(ds.get("train_triggered", False)),
        )

    def get_latest_complete_timestamp(self) -> Optional[str]:
        manifest = self._load_manifest()
        datasets = manifest.get("datasets", {}) or {}
        complete = [
            ts
            for ts, ds in datasets.items()
            if set((ds.get("files") or {}).keys()) >= set(REQUIRED_DATASET_TYPES)
        ]
        if not complete:
            return None
        # timestamp format YYYYMMDD_HHMMSS sorts lexicographically.
        return sorted(complete)[-1]

    def get_dataset_file_path(self, timestamp: str, dataset_type: str) -> Optional[Path]:
        manifest = self._load_manifest()
        ds = manifest.get("datasets", {}).get(timestamp, {})
        files = ds.get("files", {}) or {}
        filename = files.get(dataset_type)
        if not filename:
            return None
        return self.dataset_dir(timestamp) / filename

    def acquire_train_lock(self, timestamp: str) -> bool:
        """
        Cross-process best-effort lock: create a lock file atomically.
        If it already exists, someone already triggered training.
        """
        lock_path = self.dataset_dir(timestamp) / ".train.lock"
        lock_path.parent.mkdir(parents=True, exist_ok=True)
        try:
            fd = os.open(str(lock_path), os.O_CREAT | os.O_EXCL | os.O_WRONLY)
            with os.fdopen(fd, "w") as f:
                f.write(_utc_now_iso())
            return True
        except FileExistsError:
            return False

    def delete_other_timestamps(self, keep_timestamp: str) -> None:
        """
        Remove all ingested raw datasets except the one for keep_timestamp.
        Training will always use the latest (only remaining) set.
        """
        if not self.ingested_dir.exists():
            return
        manifest = self._load_manifest()
        datasets = manifest.get("datasets", {}) or {}
        removed = []
        for ts in list(datasets.keys()):
            if ts == keep_timestamp:
                continue
            removed.append(ts)
            d = self.dataset_dir(ts)
            if d.is_dir():
                try:
                    shutil.rmtree(d)
                    logger.info("Removed old raw dataset dir: %s", d)
                except OSError as e:
                    logger.warning("Could not remove old dataset dir %s: %s", d, e)
            del datasets[ts]
        if removed:
            manifest["datasets"] = datasets
            self._save_manifest(manifest)
            logger.info("Cleaned old datasets from manifest; kept only %s", keep_timestamp)
