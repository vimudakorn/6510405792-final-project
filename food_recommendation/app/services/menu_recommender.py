"""Menu recommendation service"""
from typing import Any, Dict, List, Optional, Tuple
import pandas as pd
from scipy.sparse import csr_matrix
import logging

from app.services.base_recommender import BaseRecommender
from app.core.data_loader import DataLoader
from app.services.raw_dataset import RawDataset

logger = logging.getLogger(__name__)


class MenuRecommender(BaseRecommender):
    """Menu recommendation service using LightFM"""
    
    def __init__(self):
        super().__init__(model_name="menu")
        self.data_loader = DataLoader()
        self.interactions_df: Optional[pd.DataFrame] = None
        self.menu_df: Optional[pd.DataFrame] = None
        self.users_df: Optional[pd.DataFrame] = None
        
    def load_data(self, dataset_timestamp: Optional[str] = None):
        """Load all required data (from parquet when dataset_timestamp is set, else CSV)."""
        self.dataset = None  # force fresh setup so item/user mappings match new data
        self.interactions_df, self.menu_df, self.users_df = self.data_loader.load_all(
            dataset_timestamp=dataset_timestamp
        )
        # Filter interactions to only include valid menu items
        self.interactions_df = self.data_loader.filter_valid_items(
            self.interactions_df,
            self.menu_df,
            item_id_col="menu_id"
        )
        logger.info(f"Loaded data: {len(self.interactions_df)} interactions, "
                   f"{len(self.menu_df)} menus, {len(self.users_df)} users")

    def ensure_serving_data(self) -> None:
        """Load latest parquet into interactions_df/menu_df/users_df for serving (exclude_ordered, cold start). Does not reset dataset/model."""
        ts = RawDataset().get_latest_complete_timestamp()
        if not ts:
            logger.warning("No parquet dataset for serving; _get_ordered_items and cold start may be limited.")
            return
        self.interactions_df, self.menu_df, self.users_df = self.data_loader.load_all(dataset_timestamp=ts)
        self.interactions_df = self.data_loader.filter_valid_items(
            self.interactions_df, self.menu_df, item_id_col="menu_id"
        )
        logger.info("Serving data loaded for menu recommender (timestamp=%s)", ts)

    def fill_recommendations_up_to_k(
        self,
        partial: List[int],
        k: int,
        candidate_menu_ids: Optional[List[int]] = None,
    ) -> List[int]:
        """Fill partial list up to k with popular menus not already in partial.
        If candidate_menu_ids is provided, only those menu IDs are used when filling.
        """
        if self.menu_df is None:
            self.load_data()
        out = list(partial)[:k]
        exclude = set(out)
        all_ids = self.menu_df["menu_id"].tolist()
        if candidate_menu_ids is not None:
            candidate_set = set(candidate_menu_ids)
            all_ids = [i for i in all_ids if i in candidate_set]
        candidates = [i for i in all_ids if i not in exclude]
        while len(out) < k and candidates:
            # Prefer menus that appear in interactions (popular); else any
            if self.interactions_df is not None and not self.interactions_df.empty:
                counts = self.interactions_df.groupby("menu_id").size()
                candidates_sorted = sorted(candidates, key=lambda x: counts.get(x, 0), reverse=True)
            else:
                candidates_sorted = candidates
            take = candidates_sorted[0]
            out.append(take)
            candidates = [c for c in candidates if c != take]
        return out[:k]

    def get_item_features_list(self) -> List[Tuple[int, List[str]]]:
        """Get menu features list for LightFM"""
        if self.menu_df is None:
            raise ValueError("Menu data must be loaded first")
        
        return self.data_loader.get_menu_features_list(
            self.menu_df,
            menu_id_col="menu_id"
        )
    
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
        if self.interactions_df is None or self.menu_df is None or self.users_df is None:
            self.load_data()
        
        # Fit with all menu_ids from menu_df so item features map (incl. menus with no orders)
        user_ids = self.interactions_df["user_id"].unique().tolist()
        menu_ids = self.menu_df["menu_id"].unique().tolist()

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
            item_ids=menu_ids,
            user_features=list(all_user_features),
            item_features=list(all_item_features)
        )
        
        self.dataset = self.lightfm_wrapper.dataset
        logger.info("Dataset setup completed")
    
    def train(
        self,
        epochs: int = 30,
        loss: str = "warp",
        learning_rate: float = 0.05,
        num_components: int = 20,
        num_threads: int = 4,
        dataset_timestamp: Optional[str] = None,
    ):
        """Train the menu recommendation model (from parquet when dataset_timestamp is set)."""
        # Load data if not already loaded (use same timestamp as training)
        if self.interactions_df is None:
            self.load_data(dataset_timestamp=dataset_timestamp)
        
        # Setup dataset
        if self.dataset is None:
            self.setup_dataset()
        
        # Build interaction matrix with full item set so shape matches fitted dataset
        menu_ids = self.menu_df["menu_id"].unique().tolist()
        interactions, _, _ = self.data_loader.build_interaction_matrix(
            self.interactions_df,
            user_id_col="user_id",
            item_id_col="menu_id",
            rating_col="rating",
            item_ids=menu_ids,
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
        logger.info("Menu model training completed")
    
    def _get_ordered_items(self, profile_id: str) -> List[int]:
        """Get list of menu IDs that profile has already ordered (data schema: 'user_id' column holds profile ID)."""
        if self.interactions_df is None:
            return []
        profile_interactions = self.interactions_df[
            self.interactions_df["user_id"] == profile_id
        ]
        return profile_interactions["menu_id"].unique().tolist()

    def cold_start_recommend(
        self,
        profile_id: str,
        k: int = 5,
        rules: Optional[Dict[str, List[str]]] = None,
        context: Optional[Dict[str, Any]] = None,
    ) -> List[int]:
        """Cold start: use context (age_group, budget_level) or profile in users_df or defaults."""
        if self.menu_df is None:
            self.load_data()
        context = context or {}
        if rules is None:
            rules = {
                "New": ["Thai Food", "Fast Food"],
                "Regular": ["Italian", "Japanese"],
                "VIP": ["Thai Food", "Italian", "Japanese"],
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

        eligible_menus = self.menu_df[
            self.menu_df["category"].isin(target_categories)
        ].copy()
        if eligible_menus.empty:
            eligible_menus = self.menu_df.copy()

        # Budget filter: use context budget_level if provided (all factors are PRIMARY)
        budget_level = context.get("budget_level")
        if budget_level and "price_tier" in self.menu_df.columns:
            tier_map = {"low": "price_tier_low", "medium": "price_tier_medium", "high": "price_tier_high"}
            target_tier = tier_map.get(budget_level)
            if target_tier and not eligible_menus.empty:
                eligible_menus = eligible_menus[eligible_menus["price_tier"] == target_tier]
            if eligible_menus.empty and "price_tier" in self.menu_df.columns:
                eligible_menus = self.menu_df.copy()

        candidate_menu_ids = context.get("candidate_menu_ids")
        if candidate_menu_ids is not None:
            candidate_set = set(candidate_menu_ids)
            eligible_menus = eligible_menus[eligible_menus["menu_id"].isin(candidate_set)]
            if eligible_menus.empty:
                eligible_menus = self.menu_df[self.menu_df["menu_id"].isin(candidate_set)].copy()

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
        
        if len(eligible_menus) >= k:
            recommendations = eligible_menus.sample(n=k, random_state=seed)["menu_id"].tolist()
        elif len(eligible_menus) > 0:
            recommendations = eligible_menus["menu_id"].tolist()
        else:
            fallback_df = self.menu_df
            if candidate_menu_ids is not None:
                candidate_set = set(candidate_menu_ids)
                fallback_df = self.menu_df[self.menu_df["menu_id"].isin(candidate_set)]
            if len(fallback_df) > 0:
                recommendations = fallback_df.sample(n=min(k, len(fallback_df)), random_state=seed)["menu_id"].tolist()
            else:
                recommendations = []
        return recommendations

