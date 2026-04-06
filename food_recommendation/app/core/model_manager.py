"""Model management for loading and saving LightFM models"""
import pickle
from pathlib import Path
from typing import Optional, Dict, Any, Tuple
import logging

from lightfm import LightFM
from lightfm.data import Dataset

from app.config import settings

logger = logging.getLogger(__name__)


class ModelManager:
    """Manages loading and saving of LightFM models and datasets"""
    
    def __init__(self):
        self.models: Dict[str, LightFM] = {}
        self.datasets: Dict[str, Dataset] = {}
        self.model_metadata: Dict[str, Dict[str, Any]] = {}
        
    def save_model(
        self,
        model: LightFM,
        model_name: str,
        dataset: Optional[Dataset] = None,
        metadata: Optional[Dict[str, Any]] = None
    ) -> Path:
        """Save a LightFM model to disk"""
        # Ensure models directory exists
        settings.MODELS_DIR.mkdir(parents=True, exist_ok=True)
        
        # Determine model path
        if model_name == "menu":
            model_path = settings.MENU_MODEL_PATH
        elif model_name == "restaurant":
            model_path = settings.RESTAURANT_MODEL_PATH
        else:
            model_path = settings.MODELS_DIR / f"{model_name}_model.pkl"
        
        # Save model, dataset, and metadata
        save_data = {
            "model": model,
            "dataset": dataset,
            "metadata": metadata or {}
        }
        
        with open(model_path, "wb") as f:
            pickle.dump(save_data, f)
        
        logger.info(f"Saved model '{model_name}' to {model_path}")
        return model_path
    
    def load_model(
        self,
        model_name: str,
        model_path: Optional[Path] = None
    ) -> Tuple[LightFM, Optional[Dataset], Dict[str, Any]]:
        """Load a LightFM model from disk"""
        # Determine model path
        if model_path is None:
            if model_name == "menu":
                model_path = settings.MENU_MODEL_PATH
            elif model_name == "restaurant":
                model_path = settings.RESTAURANT_MODEL_PATH
            else:
                model_path = settings.MODELS_DIR / f"{model_name}_model.pkl"
        
        if not model_path.exists():
            raise FileNotFoundError(f"Model file not found: {model_path}")
        
        with open(model_path, "rb") as f:
            save_data = pickle.load(f)
        
        model = save_data["model"]
        dataset = save_data.get("dataset")
        metadata = save_data.get("metadata", {})
        
        # Cache in memory
        self.models[model_name] = model
        if dataset:
            self.datasets[model_name] = dataset
        if metadata:
            self.model_metadata[model_name] = metadata
        
        logger.info(f"Loaded model '{model_name}' from {model_path}")
        return model, dataset, metadata
    
    def get_model(self, model_name: str) -> Optional[LightFM]:
        """Get a cached model from memory"""
        return self.models.get(model_name)
    
    def get_dataset(self, model_name: str) -> Optional[Dataset]:
        """Get a cached dataset from memory"""
        return self.datasets.get(model_name)
    
    def model_exists(self, model_name: str) -> bool:
        """Check if a model file exists"""
        if model_name == "menu":
            return settings.MENU_MODEL_PATH.exists()
        elif model_name == "restaurant":
            return settings.RESTAURANT_MODEL_PATH.exists()
        else:
            return (settings.MODELS_DIR / f"{model_name}_model.pkl").exists()
    
    def clear_cache(self, model_name: Optional[str] = None):
        """Clear cached models and datasets"""
        if model_name:
            self.models.pop(model_name, None)
            self.datasets.pop(model_name, None)
            self.model_metadata.pop(model_name, None)
        else:
            self.models.clear()
            self.datasets.clear()
            self.model_metadata.clear()

