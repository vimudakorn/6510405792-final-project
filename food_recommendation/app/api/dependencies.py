"""Shared dependencies for API routes"""
from app.services.menu_recommender import MenuRecommender
from app.services.restaurant_recommender import RestaurantRecommender
from app.services.model_trainer import ModelTrainer


def get_menu_recommender() -> MenuRecommender:
    """Dependency to get menu recommender instance"""
    return MenuRecommender()


def get_restaurant_recommender() -> RestaurantRecommender:
    """Dependency to get restaurant recommender instance"""
    return RestaurantRecommender()


def get_model_trainer() -> ModelTrainer:
    """Dependency to get model trainer instance"""
    return ModelTrainer()

