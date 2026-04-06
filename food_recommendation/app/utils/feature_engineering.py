"""Feature engineering utilities"""
from typing import Dict, Union

# Order time buckets (UTC hour): morning 6-10, lunch 11-13, afternoon 14-16, dinner 17-21, late_night 0-5 and 22-23
ORDER_TIME_BUCKETS = ["late_night", "morning", "lunch", "afternoon", "dinner"]


def age_to_group(age: Union[int, float]) -> str:
    """Convert age to age group"""
    if age <= 25:
        return "age_18_25"
    elif age <= 35:
        return "age_26_35"
    else:
        return "age_36_up"


def hour_to_preferred_time(hour: int) -> str:
    """Map hour (0-23) to preferred_time bucket. Same logic as epoch_ms_to_hour_bucket.
    Out-of-range default to lunch."""
    if hour < 0 or hour > 23:
        return "lunch"
    if 0 <= hour <= 5 or hour >= 22:
        return "late_night"
    if 6 <= hour <= 10:
        return "morning"
    if 11 <= hour <= 13:
        return "lunch"
    if 14 <= hour <= 16:
        return "afternoon"
    return "dinner"  # 17-21


def epoch_ms_to_hour_bucket(created_at_ms: Union[int, float]) -> str:
    """Map epoch millis (UTC) or pandas Timestamp to order time bucket: morning, lunch, afternoon, dinner, late_night."""
    import datetime
    try:
        # pandas Timestamp or datetime-like
        ts = getattr(created_at_ms, "timestamp", None)
        if callable(ts):
            sec = int(ts())
        else:
            sec = int(created_at_ms) // 1000
    except (TypeError, ValueError):
        sec = 0
    dt = datetime.datetime.utcfromtimestamp(sec)
    h = dt.hour
    return hour_to_preferred_time(h)


def dominant_order_bucket(counts_per_bucket: Dict[str, int]) -> str:
    """Return the bucket with highest count; default to lunch if empty."""
    if not counts_per_bucket:
        return "lunch"
    return max(counts_per_bucket, key=counts_per_bucket.get)


def avg_price_to_budget_tier(avg_price: float, low_threshold: float = 100.0, high_threshold: float = 300.0) -> str:
    """Map average order total_price to budget_tier: budget_low, budget_medium, budget_high."""
    if avg_price <= low_threshold:
        return "budget_low"
    if avg_price <= high_threshold:
        return "budget_medium"
    return "budget_high"


def price_to_price_tier(price: float, low_threshold: float = 50.0, high_threshold: float = 150.0) -> str:
    """Map item price to price_tier for item features."""
    if price <= low_threshold:
        return "price_tier_low"
    if price <= high_threshold:
        return "price_tier_medium"
    return "price_tier_high"

