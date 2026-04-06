"""Pydantic models for API requests and responses"""
from pydantic import BaseModel, ConfigDict, Field
from typing import List, Optional, Dict, Any


class RecommendationRequest(BaseModel):
    """Request model for recommendations"""
    profile_id: str = Field(..., description="Profile ID (UUID) to get recommendations for")
    k: int = Field(5, ge=1, le=50, description="Number of recommendations to return")
    exclude_ordered: bool = Field(True, description="Exclude items user has already ordered")


class RecommendationResponse(BaseModel):
    """Response model for recommendations"""
    model_config = ConfigDict(protected_namespaces=())

    profile_id: str
    recommendations: List[int] = Field(..., description="List of recommended item IDs")
    k: int
    model_type: str = Field(..., description="Type of recommendation (menu/restaurant)")


class TrainingRequest(BaseModel):
    """Request model for training"""
    epochs: int = Field(30, ge=1, le=200, description="Number of training epochs")
    loss: str = Field("warp", description="Loss function (warp, bpr, logistic)")
    learning_rate: float = Field(0.05, ge=0.001, le=1.0, description="Learning rate")
    num_components: int = Field(20, ge=1, le=100, description="Number of latent components")
    num_threads: int = Field(4, ge=1, le=16, description="Number of threads for training")
    evaluate: bool = Field(True, description="Whether to evaluate model after training")


class TrainingResponse(BaseModel):
    """Response model for training"""
    model_config = ConfigDict(protected_namespaces=())

    status: str = Field(..., description="Training status (success/error)")
    model_name: str = Field(..., description="Name of the trained model")
    message: str = Field(..., description="Status message")
    metadata: Optional[Dict[str, Any]] = Field(None, description="Training metadata")
    metrics: Optional[Dict[str, float]] = Field(None, description="Model evaluation metrics")


class ErrorResponse(BaseModel):
    """Error response model"""
    error: str = Field(..., description="Error message")
    detail: Optional[str] = Field(None, description="Detailed error information")

