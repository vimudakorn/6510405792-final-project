"""Restaurant recommendation service"""
from typing import Any, Dict, List, Optional, Tuple
import pandas as pd
from scipy.sparse import csr_matrix
import logging

from app.services.base_recommender import BaseRecommender
from app.core.data_loader import DataLoader
from app.services.raw_dataset import RawDataset

logger = logging.getLogger(__name__)


class RestaurantRecommender(BaseRecommender):
    """Restaurant recommendation service using LightFM"""
    
    def __init__(self):
        super().__init__(model_name="restaurant")
        self.data_loader = DataLoader()
        self.interactions_df: Optional[pd.DataFrame] = None
        self.menu_df: Optional[pd.DataFrame] = None
        self.users_df: Optional[pd.DataFrame] = None
        self.restaurant_df: Optional[pd.DataFrame] = None
        
    def load_data(self, dataset_timestamp: Optional[str] = None):
        """Load all required data (from parquet when dataset_timestamp is set) and create restaurant-level data."""
        self.dataset = None  # force fresh setup so item/user mappings match new data
        interactions, menu, users = self.data_loader.load_all(
            dataset_timestamp=dataset_timestamp
        )
        self.interactions_df = interactions
        self.menu_df = menu
        self.users_df = users
        
        # Create restaurant-level interactions from menu interactions
        # Aggregate by store_id (restaurant)
        restaurant_interactions = interactions.merge(
            menu[["menu_id", "store_id"]],
            on="menu_id",
            how="inner"
        )
        
        # Group by user_id and store_id to create restaurant interactions
        self.interactions_df = restaurant_interactions.groupby(
            ["user_id", "store_id"]
        ).agg({
            "ordered_at": "count"  # Count of orders per restaurant
        }).reset_index()
        self.interactions_df.rename(columns={"ordered_at": "rating"}, inplace=True)
        self.interactions_df["rating"] = 1.0  # Implicit feedback
        
        # Create restaurant features dataframe (incl. price_tier from menus if present)
        agg_dict = {
            "store_category": "first",
            "store_rating": "first",
            "menu_id": "count",
        }
        if "price_tier" in menu.columns:
            agg_dict["price_tier"] = "first"
        self.restaurant_df = menu.groupby("store_id").agg(agg_dict).reset_index()
        self.restaurant_df.rename(columns={"menu_id": "menu_count"}, inplace=True)
        if "price_tier" not in self.restaurant_df.columns:
            self.restaurant_df["price_tier"] = "price_tier_medium"
        
        logger.info(f"Loaded data: {len(self.interactions_df)} restaurant interactions, "
                   f"{len(self.restaurant_df)} restaurants, {len(self.users_df)} users")

    def ensure_serving_data(self) -> None:
        """Load latest parquet and build restaurant-level data for serving. Does not reset dataset/model."""
        ts = RawDataset().get_latest_complete_timestamp()
        if not ts:
            logger.warning("No parquet dataset for serving; _get_ordered_items and cold start may be limited.")
            return
        interactions, menu, users = self.data_loader.load_all(dataset_timestamp=ts)
        self.menu_df = menu
        self.users_df = users
        restaurant_interactions = interactions.merge(
            menu[["menu_id", "store_id"]], on="menu_id", how="inner"
        )
        self.interactions_df = restaurant_interactions.groupby(["user_id", "store_id"]).agg(
            {"ordered_at": "count"}
        ).reset_index()
        self.interactions_df.rename(columns={"ordered_at": "rating"}, inplace=True)
        self.interactions_df["rating"] = 1.0
        agg_dict = {"store_category": "first", "store_rating": "first", "menu_id": "count"}
        if "price_tier" in menu.columns:
            agg_dict["price_tier"] = "first"
        self.restaurant_df = menu.groupby("store_id").agg(agg_dict).reset_index()
        self.restaurant_df.rename(columns={"menu_id": "menu_count"}, inplace=True)
        if "price_tier" not in self.restaurant_df.columns:
            self.restaurant_df["price_tier"] = "price_tier_medium"
        logger.info("Serving data loaded for restaurant recommender (timestamp=%s)", ts)

    def fill_recommendations_up_to_k(
        self,
        partial: List[int],
        k: int,
        candidate_store_ids: Optional[List[int]] = None,
    ) -> List[int]:
        """Fill partial list up to k with top-rated restaurants not already in partial.
        If candidate_store_ids is provided, only those store IDs are used when filling.
        """
        if self.restaurant_df is None:
            self.load_data()
        out = list(partial)[:k]
        exclude = set(out)
        remaining = self.restaurant_df[~self.restaurant_df["store_id"].isin(exclude)].copy()
        if candidate_store_ids is not None:
            candidate_set = set(candidate_store_ids)
            remaining = remaining[remaining["store_id"].isin(candidate_set)]
        remaining = remaining.nlargest(k - len(out), "store_rating")
        for _, row in remaining.iterrows():
            if len(out) >= k:
                break
            out.append(int(row["store_id"]))
        return out[:k]

    def get_item_features_list(self) -> List[Tuple[int, List[str]]]:
        """Get restaurant features list for LightFM"""
        if self.restaurant_df is None:
            raise ValueError("Restaurant data must be loaded first")
        
        restaurant_features_list = []
        for _, row in self.restaurant_df.iterrows():
            features = [
                f"store_category:{row['store_category']}",
                f"store_rating:{row['store_rating']}",
                f"menu_count:{self._bucket_menu_count(row['menu_count'])}",
            ]
            if "price_tier" in self.restaurant_df.columns:
                features.append(str(row["price_tier"]))
            restaurant_features_list.append((row["store_id"], features))
        
        return restaurant_features_list
    
    def _bucket_menu_count(self, count: int) -> str:
        """Bucket menu count into categories"""
        if count <= 2:
            return "small"
        elif count <= 5:
            return "medium"
        else:
            return "large"
    
    def get_user_features_list(self) -> List[Tuple[int, List[str]]]:
        """Get user features list for LightFM"""
        if self.users_df is None:
            raise ValueError("User data must be loaded first")
        
        # Filter users to only include those with interactions
        if self.interactions_df is not None:
            valid_user_ids = set(self.interactions_df["user_id"].unique())
            filtered_users_df = self.users_df[
                self.users_df["user_id"].isin(valid_user_ids)
            ]
        else:
            filtered_users_df = self.users_df
        
        return self.data_loader.get_user_features_list(
            filtered_users_df,
            user_id_col="user_id"
        )
    
    def prepare_features(self) -> Tuple[csr_matrix, csr_matrix]:
        """Prepare user and item features matrices"""
        if self.dataset is None:
            raise ValueError("Dataset must be created before preparing features")
        
        # Get feature lists
        user_features_list = self.get_user_features_list()
        item_features_list = self.get_item_features_list()
        
        # Build feature matrices
        user_features = self.lightfm_wrapper.build_user_features(user_features_list)
        item_features = self.lightfm_wrapper.build_item_features(item_features_list)
        
        return user_features, item_features
    
    def setup_dataset(self):
        """Setup LightFM dataset with all required data"""
        if self.interactions_df is None or self.restaurant_df is None or self.users_df is None:
            self.load_data()
        
        # Fit with all store_ids from restaurant_df so item features map
        user_ids = self.interactions_df["user_id"].unique().tolist()
        restaurant_ids = self.restaurant_df["store_id"].unique().tolist()

        # Get all features
        user_features_list = self.get_user_features_list()
        item_features_list = self.get_item_features_list()
        
        # Collect all unique feature strings
        all_user_features = set()
        for _, feats in user_features_list:
            all_user_features.update(feats)
        
        all_item_features = set()
        for _, feats in item_features_list:
            all_item_features.update(feats)
        
        # Create and fit dataset
        self.lightfm_wrapper.create_dataset()
        self.lightfm_wrapper.fit_dataset(
            user_ids=user_ids,
            item_ids=restaurant_ids,
            user_features=list(all_user_features),
            item_features=list(all_item_features)
        )
        
        self.dataset = self.lightfm_wrapper.dataset
        logger.info("Restaurant dataset setup completed")
    
    def train(
        self,
        epochs: int = 30,
        loss: str = "warp",
        learning_rate: float = 0.05,
        num_components: int = 20,
        num_threads: int = 4,
        dataset_timestamp: Optional[str] = None,
    ):
        """Train the restaurant recommendation model (from parquet when dataset_timestamp is set)."""
        # Load data if not already loaded
        if self.interactions_df is None:
            self.load_data(dataset_timestamp=dataset_timestamp)
        
        # Setup dataset
        if self.dataset is None:
            self.setup_dataset()
        
        # Build interaction matrix with full item set so shape matches fitted dataset
        store_ids = self.restaurant_df["store_id"].unique().tolist()
        interactions, _, _ = self.data_loader.build_interaction_matrix(
            self.interactions_df,
            user_id_col="user_id",
            item_id_col="store_id",
            rating_col="rating",
            item_ids=store_ids,
        )
        
        # Prepare features
        self.user_features, self.item_features = self.prepare_features()
        
        # Create and train model
        self.model = self.lightfm_wrapper.create_model(
            loss=loss,
            learning_rate=learning_rate,
            no_components=num_components
        )
        
        self.lightfm_wrapper.model = self.model
        self.lightfm_wrapper.train_model(
            interactions=interactions,
            user_features=self.user_features,
            item_features=self.item_features,
            epochs=epochs,
            num_threads=num_threads
        )
        
        self.is_trained = True
        logger.info("Restaurant model training completed")
    
    def _get_ordered_items(self, profile_id: str) -> List[int]:
        """Get list of restaurant IDs (store_id) that profile has already ordered from (data schema: 'user_id' holds profile ID)."""
        if self.interactions_df is None:
            return []
        profile_interactions = self.interactions_df[
            self.interactions_df["user_id"] == profile_id
        ]
        return profile_interactions["store_id"].unique().tolist()

    def cold_start_recommend(
        self,
        profile_id: str,
        k: int = 5,
        rules: Optional[Dict[str, List[str]]] = None,
        context: Optional[Dict[str, Any]] = None,
    ) -> List[int]:
        """Cold start: use context (age_group, budget_level) or profile in users_df or defaults."""
        if self.restaurant_df is None:
            self.load_data()
        context = context or {}
        if rules is None:
            rules = {
                "New": ["Fast Food", "Thai"],
                "Regular": ["Italian", "Japanese"],
                "VIP": ["Thai", "Italian", "Japanese"],
            }

        # Age and hour are REQUIRED from API - use context directly (no fallback)
        age_group = context.get("age_group")
        if age_group is None:
            # Should not happen if API validates correctly, but provide default
            age_group = "age_26_35"

        if age_group == "age_18_25":
            target_categories = rules.get("New", [])
        elif age_group == "age_26_35":
            target_categories = rules.get("Regular", [])
        else:
            target_categories = rules.get("VIP", [])

        eligible_restaurants = self.restaurant_df[
            self.restaurant_df["store_category"].isin(target_categories)
        ].copy()
        if eligible_restaurants.empty:
            eligible_restaurants = self.restaurant_df.copy()

        # Budget filter: use context budget_level if provided (all factors are PRIMARY)
        budget_level = context.get("budget_level")
        if budget_level and "price_tier" in self.restaurant_df.columns:
            tier_map = {"low": "price_tier_low", "medium": "price_tier_medium", "high": "price_tier_high"}
            target_tier = tier_map.get(budget_level)
            if target_tier and not eligible_restaurants.empty:
                eligible_restaurants = eligible_restaurants[eligible_restaurants["price_tier"] == target_tier]
            if eligible_restaurants.empty and "price_tier" in self.restaurant_df.columns:
                eligible_restaurants = self.restaurant_df.copy()

        candidate_store_ids = context.get("candidate_store_ids")
        if candidate_store_ids is not None:
            candidate_set = set(candidate_store_ids)
            eligible_restaurants = eligible_restaurants[eligible_restaurants["store_id"].isin(candidate_set)]
            if eligible_restaurants.empty:
                eligible_restaurants = self.restaurant_df[self.restaurant_df["store_id"].isin(candidate_set)].copy()
                if eligible_restaurants.empty:
                    eligible_restaurants = self.restaurant_df.copy()

        # Hour and gender are REQUIRED from API - use context directly (no fallback)
        # Age, time, and gender are PRIMARY factors
        preferred_time = context.get("preferred_time")
        if preferred_time is None:
            # Should not happen if API validates correctly, but provide default
            preferred_time = "lunch"
        
        gender = context.get("gender")
        if gender is None:
            # Should not happen if API validates correctly, but provide default
            gender = "unknown"
        
        # Use deterministic seed from age_group + preferred_time + gender (PRIMARY) + profile_id (supplementary)
        # So same age+time+gender gets similar recommendations, but different profile adds variation
        seed_str = f"{age_group}:{preferred_time}:{gender}:{profile_id}"
        seed = hash(seed_str) % (2**31)  # Convert to positive int32 range
        
        # Sort by rating/menu_count, then shuffle with seed to add diversity while keeping quality
        eligible_restaurants = eligible_restaurants.sort_values(
            by=["store_rating", "menu_count"], ascending=[False, False]
        )
        if len(eligible_restaurants) >= k:
            # Shuffle top candidates with seed, then take k
            top_candidates = eligible_restaurants.head(min(k * 2, len(eligible_restaurants)))
            shuffled = top_candidates.sample(frac=1, random_state=seed)
            recommendations = shuffled.head(k)["store_id"].tolist()
        elif len(eligible_restaurants) > 0:
            recommendations = eligible_restaurants["store_id"].tolist()
        else:
            fallback_df = self.restaurant_df
            if candidate_store_ids is not None:
                candidate_set = set(candidate_store_ids)
                fallback_df = self.restaurant_df[self.restaurant_df["store_id"].isin(candidate_set)]
            if len(fallback_df) > 0:
                # Sort by rating, then shuffle with seed
                sorted_fallback = fallback_df.nlargest(min(k * 2, len(fallback_df)), "store_rating")
                shuffled = sorted_fallback.sample(frac=1, random_state=seed)
                recommendations = shuffled.head(k)["store_id"].tolist()
            else:
                recommendations = []
        return recommendations

