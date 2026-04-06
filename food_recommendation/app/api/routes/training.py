"""Training API routes (parquet-only)."""
from fastapi import APIRouter, HTTPException, BackgroundTasks
import logging

from app.models.recommendation import TrainingRequest, TrainingResponse, ErrorResponse
from app.services.model_trainer import ModelTrainer
from app.services.raw_dataset import RawDataset

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/train", tags=["training"])

# Initialize trainer
trainer = ModelTrainer()


def _get_latest_timestamp() -> str:
    """Return latest complete parquet timestamp; raise if none."""
    ts = RawDataset().get_latest_complete_timestamp()
    if not ts:
        raise HTTPException(
            status_code=503,
            detail="No ingested parquet dataset. Upload data via POST /api/v1/data/upload or /api/v1/data/upload/batch first.",
        )
    return ts


@router.post("/menu", response_model=TrainingResponse)
async def train_menu_model(
    request: TrainingRequest,
    background_tasks: BackgroundTasks,
):
    """Train the menu recommendation model from the latest parquet snapshot."""
    try:
        timestamp = _get_latest_timestamp()
        logger.info("Training menu model with params=%s, dataset_timestamp=%s", request.dict(), timestamp)
        result = trainer.train_menu_model(
            epochs=request.epochs,
            loss=request.loss,
            learning_rate=request.learning_rate,
            num_components=request.num_components,
            num_threads=request.num_threads,
            evaluate=request.evaluate,
            dataset_timestamp=timestamp,
        )
        if result["status"] == "error":
            raise HTTPException(status_code=500, detail=result["message"])
        return TrainingResponse(**result)
    except HTTPException:
        raise
    except Exception as e:
        logger.error("Error training menu model: %s", e)
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/restaurant", response_model=TrainingResponse)
async def train_restaurant_model(
    request: TrainingRequest,
    background_tasks: BackgroundTasks,
):
    """Train the restaurant recommendation model from the latest parquet snapshot."""
    try:
        timestamp = _get_latest_timestamp()
        logger.info("Training restaurant model with params=%s, dataset_timestamp=%s", request.dict(), timestamp)
        result = trainer.train_restaurant_model(
            epochs=request.epochs,
            loss=request.loss,
            learning_rate=request.learning_rate,
            num_components=request.num_components,
            num_threads=request.num_threads,
            evaluate=request.evaluate,
            dataset_timestamp=timestamp,
        )
        if result["status"] == "error":
            raise HTTPException(status_code=500, detail=result["message"])
        return TrainingResponse(**result)
    except HTTPException:
        raise
    except Exception as e:
        logger.error("Error training restaurant model: %s", e)
        raise HTTPException(status_code=500, detail=str(e))

