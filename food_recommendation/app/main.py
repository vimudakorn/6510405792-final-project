"""FastAPI application entry point"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import logging

from app.config import settings
from app.api.routes import recommendations, training, datasets

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(name)s - %(levelname)s - %(message)s"
)

logger = logging.getLogger(__name__)

# Create FastAPI app
app = FastAPI(
    title=settings.API_TITLE,
    version=settings.API_VERSION,
    description=settings.API_DESCRIPTION
)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify allowed origins
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(recommendations.router)
app.include_router(training.router)
app.include_router(datasets.router)


@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "message": "KU Food Recommendation API",
        "version": settings.API_VERSION,
        "docs": "/docs",
        "endpoints": {
            "menu_recommendations": "/recommendations/menu/{profile_id}",
            "restaurant_recommendations": "/recommendations/restaurant/{profile_id}",
            "train_menu": "/train/menu",
            "train_restaurant": "/train/restaurant",
            "dataset_upload_batch": "/api/v1/data/upload/batch"
        }
    }


@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {"status": "healthy"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=8000,
        reload=True
    )

