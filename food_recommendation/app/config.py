"""Configuration settings for the application"""
from pydantic_settings import BaseSettings
from pathlib import Path
from typing import Optional


class Settings(BaseSettings):
    """Application settings"""
    
    # API Settings
    API_TITLE: str = "KU Food Recommendation API"
    API_VERSION: str = "1.0.0"
    API_DESCRIPTION: str = "FastAPI-based recommendation system for food menus and restaurants"
    
    # Data Paths (parquet-only ingestion)
    BASE_DIR: Path = Path(__file__).parent.parent
    INGESTED_DATA_DIR: Path = BASE_DIR / "data" / "ingested"
    MODELS_DIR: Path = BASE_DIR / "models"
    DATASET_MANIFEST_PATH: Path = INGESTED_DATA_DIR / "datasets.json"

    # Model Paths
    MENU_MODEL_PATH: Path = MODELS_DIR / "menu_model.pkl"
    RESTAURANT_MODEL_PATH: Path = MODELS_DIR / "restaurant_model.pkl"
    
    # Training Defaults
    DEFAULT_EPOCHS: int = 30
    DEFAULT_LOSS: str = "warp"
    DEFAULT_NUM_THREADS: int = 4
    DEFAULT_NUM_COMPONENTS: int = 20
    DEFAULT_LEARNING_RATE: float = 0.05
    
    # Recommendation Defaults
    DEFAULT_K: int = 5
    DEFAULT_EXCLUDE_ORDERED: bool = True
    
    # Model Training Settings
    TEST_SET_FRACTION: float = 0.2
    
    class Config:
        env_file = ".env"
        case_sensitive = True


# Global settings instance
settings = Settings()

