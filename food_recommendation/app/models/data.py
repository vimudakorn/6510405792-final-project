"""Data models for internal use"""
from typing import Optional
from pydantic import BaseModel


class User(BaseModel):
    """User data model"""
    user_id: int
    age: int
    gender: str
    job: str


class Menu(BaseModel):
    """Menu data model"""
    menu_id: int
    store_id: int
    menu_name: str
    category: str
    price: float
    store_rating: float
    store_category: str


class Interaction(BaseModel):
    """Interaction data model"""
    user_id: int
    menu_id: int
    ordered_at: Optional[str] = None
    rating: float = 1.0

