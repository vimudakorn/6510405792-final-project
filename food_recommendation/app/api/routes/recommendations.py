"""Recommendation API routes"""
from fastapi import APIRouter, HTTPException, Query
from typing import Any, Dict, List, Optional
import logging

from app.models.recommendation import RecommendationResponse, ErrorResponse
from app.services.menu_recommender import MenuRecommender
from app.services.restaurant_recommender import RestaurantRecommender
from app.utils.feature_engineering import age_to_group, hour_to_preferred_time

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/recommendations", tags=["recommendations"])

# Optional cold-start context (age_group, budget_level, preferred_time)
VALID_AGE_GROUPS = ("age_18_25", "age_26_35", "age_36_up")
VALID_BUDGET_LEVELS = ("low", "medium", "high")
VALID_PREFERRED_TIMES = ("morning", "lunch", "afternoon", "dinner", "late_night")

# Initialize recommenders (singleton pattern)
menu_recommender = MenuRecommender()
restaurant_recommender = RestaurantRecommender()


def _parse_comma_ids(value: Optional[str]) -> Optional[List[int]]:
    """Parse comma-separated string of IDs to list of ints. Returns None if empty or None."""
    if not value or not value.strip():
        return None
    out = []
    for part in value.strip().split(","):
        part = part.strip()
        if part:
            try:
                out.append(int(part))
            except ValueError:
                continue
    return out if out else None


def _cold_start_context(
    age_group: Optional[str],
    budget_level: Optional[str],
    preferred_time: Optional[str],
    candidate_menu_ids: Optional[List[int]] = None,
    candidate_store_ids: Optional[List[int]] = None,
) -> Dict[str, Any]:
    """Build context dict for cold start; only include valid values."""
    ctx: Dict[str, Any] = {}
    if age_group and age_group.strip() in VALID_AGE_GROUPS:
        ctx["age_group"] = age_group.strip()
    if budget_level and budget_level.strip().lower() in VALID_BUDGET_LEVELS:
        ctx["budget_level"] = budget_level.strip().lower()
    if preferred_time and preferred_time.strip().lower() in VALID_PREFERRED_TIMES:
        ctx["preferred_time"] = preferred_time.strip().lower()
    if candidate_menu_ids is not None:
        ctx["candidate_menu_ids"] = candidate_menu_ids
    if candidate_store_ids is not None:
        ctx["candidate_store_ids"] = candidate_store_ids
    return ctx


def _menu_recommend_with_fallback(
    profile_id: str,
    k: int,
    exclude_ordered: bool,
    context: Optional[Dict[str, Any]] = None,
    candidate_menu_ids: Optional[List[int]] = None,
):
    """Get menu recommendations; fallback to cold start if empty; fill up to k."""
    if not menu_recommender.is_trained:
        loaded = menu_recommender.load_model()
        if not loaded:
            raise HTTPException(
                status_code=503,
                detail="Menu model not trained. Please train the model first."
            )
    recommendations = []
    try:
        recommendations = menu_recommender.recommend(
            profile_id=profile_id,
            k=k,
            exclude_ordered=exclude_ordered,
            candidate_item_ids=candidate_menu_ids,
            context=context,
        )
    except ValueError:
        pass  # profile not in mapping
    if not recommendations:
        recommendations = menu_recommender.cold_start_recommend(
            profile_id=profile_id, k=k, context=context or {}
        )
    recommendations = menu_recommender.fill_recommendations_up_to_k(
        recommendations, k, candidate_menu_ids=candidate_menu_ids
    )
    return recommendations


@router.get("/menu/{profile_id}", response_model=RecommendationResponse)
async def get_menu_recommendations(
    profile_id: str,
    age: int = Query(..., ge=0, le=120, description="Age in years (required, converted to age_group internally)"),
    hour: int = Query(..., ge=0, le=23, description="Hour of day 0-23 (required, converted to preferred_time internally)"),
    gender: str = Query(..., description="Gender (required: male | female)"),
    k: int = Query(5, ge=1, le=50, description="Number of recommendations"),
    exclude_ordered: bool = Query(True, description="Exclude already ordered items"),
    candidate_menu_ids: Optional[str] = Query(None, description="Optional comma-separated menu IDs to restrict recommendations"),
    budget_level: Optional[str] = Query(None, description="Cold start: low | medium | high"),
):
    """Get menu recommendations for a profile (personalized or cold start; always up to k).
    Age, hour, and gender are REQUIRED. All factors (age/hour/gender/budget/profile_id) are used for prediction."""
    candidate_ids = _parse_comma_ids(candidate_menu_ids)
    ag = age_to_group(age)  # Always convert since age is required
    pt = hour_to_preferred_time(hour)  # Always convert since hour is required
    context = _cold_start_context(ag, budget_level, pt, candidate_menu_ids=candidate_ids)
    context["gender"] = gender.strip().lower()  # Add gender to context
    try:
        recommendations = _menu_recommend_with_fallback(
            profile_id, k, exclude_ordered, context, candidate_menu_ids=candidate_ids
        )
        return RecommendationResponse(
            profile_id=profile_id,
            recommendations=recommendations,
            k=k,
            model_type="menu"
        )
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error in menu recommendations: {e}")
        raise HTTPException(status_code=500, detail=str(e))


def _restaurant_recommend_with_fallback(
    profile_id: str,
    k: int,
    exclude_ordered: bool,
    context: Optional[Dict[str, Any]] = None,
    candidate_store_ids: Optional[List[int]] = None,
):
    """Get restaurant recommendations; fallback to cold start if empty; fill up to k."""
    if not restaurant_recommender.is_trained:
        loaded = restaurant_recommender.load_model()
        if not loaded:
            raise HTTPException(
                status_code=503,
                detail="Restaurant model not trained. Please train the model first."
            )
    recommendations = []
    try:
        recommendations = restaurant_recommender.recommend(
            profile_id=profile_id,
            k=k,
            exclude_ordered=exclude_ordered,
            candidate_item_ids=candidate_store_ids,
            context=context,
        )
    except ValueError:
        pass
    if not recommendations:
        recommendations = restaurant_recommender.cold_start_recommend(
            profile_id=profile_id, k=k, context=context or {}
        )
    recommendations = restaurant_recommender.fill_recommendations_up_to_k(
        recommendations, k, candidate_store_ids=candidate_store_ids
    )
    return recommendations


@router.get("/restaurant/{profile_id}", response_model=RecommendationResponse)
async def get_restaurant_recommendations(
    profile_id: str,
    age: int = Query(..., ge=0, le=120, description="Age in years (required, converted to age_group internally)"),
    hour: int = Query(..., ge=0, le=23, description="Hour of day 0-23 (required, converted to preferred_time internally)"),
    gender: str = Query(..., description="Gender (required: male | female)"),
    k: int = Query(5, ge=1, le=50, description="Number of recommendations"),
    exclude_ordered: bool = Query(True, description="Exclude already visited restaurants"),
    candidate_store_ids: Optional[str] = Query(None, description="Optional comma-separated store IDs to restrict recommendations"),
    budget_level: Optional[str] = Query(None, description="Cold start: low | medium | high"),
):
    """Get restaurant recommendations for a profile (personalized or cold start; always up to k).
    Age, hour, and gender are REQUIRED. All factors (age/hour/gender/budget/profile_id) are used for prediction."""
    candidate_ids = _parse_comma_ids(candidate_store_ids)
    ag = age_to_group(age)  # Always convert since age is required
    pt = hour_to_preferred_time(hour)  # Always convert since hour is required
    context = _cold_start_context(ag, budget_level, pt, candidate_store_ids=candidate_ids)
    context["gender"] = gender.strip().lower()  # Add gender to context
    try:
        recommendations = _restaurant_recommend_with_fallback(
            profile_id, k, exclude_ordered, context, candidate_store_ids=candidate_ids
        )
        return RecommendationResponse(
            profile_id=profile_id,
            recommendations=recommendations,
            k=k,
            model_type="restaurant"
        )
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error in restaurant recommendations: {e}")
        raise HTTPException(status_code=500, detail=str(e))

