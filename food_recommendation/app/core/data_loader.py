"""Data loading and preprocessing utilities"""
from __future__ import annotations

import logging
import pandas as pd
import numpy as np
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple, Union
from datetime import datetime, timezone
from scipy.sparse import csr_matrix
from lightfm.data import Dataset
from lightfm.cross_validation import random_train_test_split

from app.config import settings
from app.utils.feature_engineering import (
    age_to_group,
    avg_price_to_budget_tier,
    dominant_order_bucket,
    epoch_ms_to_hour_bucket,
    price_to_price_tier,
)
from app.services.raw_dataset import RawDataset, REQUIRED_DATASET_TYPES

logger = logging.getLogger(__name__)


class DataLoader:
    """Loads data from ingested parquet only (no CSV)."""

    def __init__(self):
        self.interactions_df: Optional[pd.DataFrame] = None
        self.menu_df: Optional[pd.DataFrame] = None
        self.users_df: Optional[pd.DataFrame] = None

    def load_all(
        self, dataset_timestamp: Optional[str] = None
    ) -> Tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame]:
        """
        Load interactions, menu features, and users from parquet.
        If dataset_timestamp is None, uses the latest complete snapshot from the manifest.
        """
        if not dataset_timestamp:
            ts = RawDataset().get_latest_complete_timestamp()
            if not ts:
                raise ValueError(
                    "No ingested parquet dataset. Upload data via /api/v1/data/upload or /upload/batch first."
                )
            dataset_timestamp = ts
        return self.load_all_from_dataset(dataset_timestamp)

    def load_all_from_dataset(
        self, timestamp: str
    ) -> Tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame]:
        """Load interactions, menu features, and users from ingested parquet for one timestamp."""
        raw = RawDataset()
        orders_df, order_items_df, users_df, menus_df, stores_df = self._load_raw_parquet(
            raw, timestamp
        )
        self.interactions_df = self._build_interactions_from_raw(orders_df, order_items_df)
        self.menu_df = self._build_menu_features_from_raw(menus_df, stores_df)
        self.users_df = self._build_users_from_raw(users_df, orders_df)
        return self.interactions_df, self.menu_df, self.users_df

    def _load_raw_parquet(
        self, raw: RawDataset, timestamp: str
    ) -> Tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame, pd.DataFrame, pd.DataFrame]:
        """Read 5 parquet files for the given timestamp; return (orders, order_items, users, menus, stores)."""
        out = []
        for dataset_type in REQUIRED_DATASET_TYPES:
            path = raw.get_dataset_file_path(timestamp, dataset_type)
            if path is None or not path.exists():
                raise FileNotFoundError(
                    f"parquet not found for timestamp={timestamp!r}, type={dataset_type!r}"
                )
            out.append(pd.read_parquet(path))
        return tuple(out)

    def _build_interactions_from_raw(
        self, orders_df: pd.DataFrame, order_items_df: pd.DataFrame
    ) -> pd.DataFrame:
        """Build interactions with user_id (str), menu_id (int), ordered_at, rating."""
        merged = order_items_df.merge(
            orders_df[["order_id", "user_id", "created_at"]],
            on="order_id",
            how="inner",
        )
        interactions = merged[["user_id", "menu_id", "created_at"]].copy()
        interactions = interactions.rename(columns={"created_at": "ordered_at"})
        interactions["rating"] = 1.0
        return interactions

    def _build_menu_features_from_raw(
        self, menus_df: pd.DataFrame, stores_df: pd.DataFrame
    ) -> pd.DataFrame:
        """Build menu_df: menu_id, store_id, category, price, price_tier, store_rating, store_category (and name)."""
        merged = menus_df.merge(stores_df, on="store_id", how="left")
        price = merged["price"].fillna(0.0).astype(float)
        menu_df = pd.DataFrame({
            "menu_id": merged["menu_id"],
            "store_id": merged["store_id"],
            "name": merged["name"],
            "category": merged["category_name"].fillna("Unknown").astype(str),
            "price": price,
            "price_tier": price.apply(price_to_price_tier),
            "store_rating": merged["rating"].fillna(0.0).astype(float),
            "store_category": "Unknown",
        })
        return menu_df

    def _build_users_from_raw(
        self, users_df: pd.DataFrame, orders_df: pd.DataFrame
    ) -> pd.DataFrame:
        """Build users_df: user_id, gender, age, age_group, gender_f, budget_tier, order_time_tier."""
        users = users_df[["user_id"]].copy()
        users["gender"] = users_df["gender"].fillna("unknown").astype(str).str.strip()
        users["gender_f"] = "gender:" + users["gender"]

        def age_from_dob(dob) -> Optional[int]:
            if pd.isna(dob):
                return None
            try:
                if isinstance(dob, str):
                    d = datetime.fromisoformat(dob.replace("Z", "+00:00")).date()
                else:
                    d = pd.Timestamp(dob).date()
                today = datetime.now(timezone.utc).date()
                return int((today - d).days / 365.25)
            except Exception:
                return None

        users["age"] = users_df["date_of_birth"].apply(age_from_dob)
        users["age"] = users["age"].fillna(30).astype(int)
        users["age_group"] = users["age"].apply(age_to_group)

        # Budget tier from orders.total_price (avg per user)
        if not orders_df.empty and "total_price" in orders_df.columns:
            avg_by_user = orders_df.groupby("user_id")["total_price"].mean()
            users["budget_tier"] = users["user_id"].map(
                lambda u: avg_price_to_budget_tier(avg_by_user.get(u, 150.0))
            )
        else:
            users["budget_tier"] = "budget_medium"

        # Order time tier (dominant bucket from orders.created_at)
        if not orders_df.empty and "created_at" in orders_df.columns:
            orders_copy = orders_df.copy()
            orders_copy["_bucket"] = orders_copy["created_at"].apply(epoch_ms_to_hour_bucket)
            counts = orders_copy.groupby(["user_id", "_bucket"]).size().unstack(fill_value=0)

            def dominant_for_user(uid):
                if uid not in counts.index:
                    return "order_time_lunch"
                row = counts.loc[uid]
                if row.sum() == 0:
                    return "order_time_lunch"
                return "order_time_" + dominant_order_bucket(row.to_dict())

            users["order_time_tier"] = users["user_id"].map(dominant_for_user)
        else:
            users["order_time_tier"] = "order_time_lunch"

        return users
    
    def filter_valid_items(
        self, 
        interactions_df: pd.DataFrame, 
        item_df: pd.DataFrame,
        item_id_col: str = "menu_id"
    ) -> pd.DataFrame:
        """Filter interactions to only include items present in item features"""
        valid_items = set(item_df[item_id_col])
        filtered = interactions_df[interactions_df[item_id_col].isin(valid_items)].copy()
        return filtered
    
    def build_interaction_matrix(
        self,
        interactions_df: pd.DataFrame,
        user_id_col: str = "user_id",
        item_id_col: str = "menu_id",
        rating_col: str = "rating",
        user_ids: Optional[List[Any]] = None,
        item_ids: Optional[List[Any]] = None,
    ) -> Tuple[csr_matrix, Dict[Any, int], Dict[Any, int]]:
        """
        Build sparse interaction matrix. If user_ids/item_ids are given, use them
        for mapping so the matrix shape matches a fitted LightFM dataset (e.g. all
        menu_ids from menu_df so item features map correctly).
        """
        if user_ids is not None:
            user_mapping = {u: i for i, u in enumerate(user_ids)}
        else:
            user_ids = interactions_df[user_id_col].unique().tolist()
            user_mapping = {u: i for i, u in enumerate(user_ids)}
        if item_ids is not None:
            item_mapping = {m: i for i, m in enumerate(item_ids)}
        else:
            item_ids = interactions_df[item_id_col].unique().tolist()
            item_mapping = {m: i for i, m in enumerate(item_ids)}

        df = interactions_df
        valid = df[user_id_col].isin(user_mapping) & df[item_id_col].isin(item_mapping)
        df = df.loc[valid].copy()
        df["user_idx"] = df[user_id_col].map(user_mapping)
        df["item_idx"] = df[item_id_col].map(item_mapping)

        interactions = csr_matrix(
            (df[rating_col], (df["user_idx"], df["item_idx"])),
            shape=(len(user_mapping), len(item_mapping)),
        )
        return interactions, user_mapping, item_mapping
    
    def split_train_test(
        self,
        interactions: csr_matrix,
        test_percentage: float = None
    ) -> Tuple[csr_matrix, csr_matrix]:
        """Split interactions into train and test sets"""
        if test_percentage is None:
            test_percentage = settings.TEST_SET_FRACTION
            
        train, test = random_train_test_split(
            interactions,
            test_percentage=test_percentage
        )
        return train, test
    
    def get_user_features_list(
        self,
        users_df: pd.DataFrame,
        user_id_col: str = "user_id"
    ) -> List[Tuple[Any, List[str]]]:
        """Build user features list for LightFM: age_group, gender_f, budget_tier, order_time_tier; job optional."""
        user_features_list = []
        for _, row in users_df.iterrows():
            feats = [
                row["age_group"],
                row["gender_f"],
            ]
            if "budget_tier" in users_df.columns and pd.notna(row.get("budget_tier")):
                feats.append(str(row["budget_tier"]))
            if "order_time_tier" in users_df.columns and pd.notna(row.get("order_time_tier")):
                feats.append(str(row["order_time_tier"]))
            if "job" in users_df.columns and pd.notna(row.get("job")):
                feats.append(str(row["job"]))
            user_features_list.append((row[user_id_col], feats))
        return user_features_list
    
    def get_menu_features_list(
        self,
        menu_df: pd.DataFrame,
        menu_id_col: str = "menu_id"
    ) -> List[Tuple[Any, List[str]]]:
        """Build menu features list for LightFM (category, store_category, store_rating, price_tier)."""
        item_features_list = []
        for _, row in menu_df.iterrows():
            features = [
                f"category:{row['category']}",
                f"store_category:{row['store_category']}",
                f"store_rating:{row['store_rating']}",
            ]
            if "price_tier" in menu_df.columns:
                features.append(str(row["price_tier"]))
            item_features_list.append((row[menu_id_col], features))
        return item_features_list

