"""Base recommender class for all recommendation types"""
from abc import ABC, abstractmethod
from typing import List, Optional, Dict, Any, Tuple
import logging
import pandas as pd

from scipy.sparse import csr_matrix
from lightfm import LightFM
from lightfm.data import Dataset

from app.core.model_manager import ModelManager
from app.core.lightfm_wrapper import LightFMWrapper

logger = logging.getLogger(__name__)


class BaseRecommender(ABC):
    """Abstract base class for all recommenders"""
    
    def __init__(self, model_name: str):
        self.model_name = model_name
        self.model_manager = ModelManager()
        self.lightfm_wrapper = LightFMWrapper()
        self.model: Optional[LightFM] = None
        self.dataset: Optional[Dataset] = None
        self.user_features: Optional[csr_matrix] = None
        self.item_features: Optional[csr_matrix] = None
        self.is_trained = False
        
    @abstractmethod
    def prepare_features(self) -> Tuple[csr_matrix, csr_matrix]:
        """Prepare user and item features matrices. Must be implemented by subclasses."""
        pass
    
    @abstractmethod
    def get_item_features_list(self) -> List[Tuple[int, List[str]]]:
        """Get item features list. Must be implemented by subclasses."""
        pass
    
    @abstractmethod
    def get_user_features_list(self) -> List[Tuple[int, List[str]]]:
        """Get user features list. Must be implemented by subclasses."""
        pass
    
    def load_model(self) -> bool:
        """Load a trained model from disk"""
        try:
            if self.model_manager.model_exists(self.model_name):
                self.model, self.dataset, metadata = self.model_manager.load_model(
                    self.model_name
                )
                self.is_trained = True
                
                # Restore wrapper state
                if self.dataset:
                    self.lightfm_wrapper.dataset = self.dataset

                # Load latest parquet for serving (interactions_df, etc.) without resetting dataset
                ensure_serving = getattr(self, "ensure_serving_data", None)
                if callable(ensure_serving):
                    ensure_serving()

                logger.info(f"Loaded {self.model_name} model successfully")
                return True
            else:
                logger.warning(f"Model {self.model_name} not found")
                return False
        except Exception as e:
            logger.error(f"Error loading model: {e}")
            return False
    
    def save_model(self, metadata: Optional[Dict[str, Any]] = None):
        """Save the trained model to disk"""
        if not self.is_trained or self.model is None:
            raise ValueError("Model must be trained before saving")
        
        self.model_manager.save_model(
            model=self.model,
            model_name=self.model_name,
            dataset=self.dataset,
            metadata=metadata
        )
        logger.info(f"Saved {self.model_name} model")
    
    def train(
        self,
        interactions: csr_matrix,
        epochs: int = 30,
        loss: str = "warp",
        learning_rate: float = 0.05,
        num_components: int = 20,
        num_threads: int = 4,
        **kwargs
    ):
        """Train the recommendation model"""
        # Prepare features
        self.user_features, self.item_features = self.prepare_features()
        
        # Create model
        self.model = self.lightfm_wrapper.create_model(
            loss=loss,
            learning_rate=learning_rate,
            no_components=num_components
        )
        
        # Train model
        self.lightfm_wrapper.model = self.model
        self.lightfm_wrapper.train_model(
            interactions=interactions,
            user_features=self.user_features,
            item_features=self.item_features,
            epochs=epochs,
            num_threads=num_threads
        )
        
        self.is_trained = True
        logger.info(f"Trained {self.model_name} model")
    
    def recommend(
        self,
        profile_id: str,
        k: int = 5,
        exclude_ordered: bool = True,
        candidate_item_ids: Optional[List[int]] = None,
        context: Optional[Dict[str, Any]] = None,
    ) -> List[int]:
        """Get recommendations for a profile. All factors (age/hour/budget/profile_id) are PRIMARY and used together.
        If candidate_item_ids is set, only those items are considered."""
        if not self.is_trained or self.model is None:
            raise ValueError("Model must be trained before making recommendations")

        exclude_items = None
        if exclude_ordered:
            exclude_items = self._get_ordered_items(profile_id)

        # Build user_features combining profile_id features from training data (if exists) + context features
        # All factors (age/hour/budget/profile_id) are PRIMARY and used together
        user_features_for_prediction = self.user_features
        use_context_features = False
        if context:
            context_features = self._build_user_features_from_context(profile_id, context)
            if context_features is not None:
                user_features_for_prediction = context_features
                use_context_features = True

        try:
            recommendations = self.lightfm_wrapper.recommend(
                profile_id=profile_id,
                k=k,
                user_features=user_features_for_prediction,
                item_features=self.item_features,
                exclude_items=exclude_items,
                candidate_item_ids=candidate_item_ids,
            )
            # If we used context features and got results, return them
            # Otherwise if profile not in mapping, will raise ValueError and fallback to cold start
            return recommendations
        except ValueError:
            # Profile not in mapping - if we have context, use cold start with context
            # All factors (age/hour/budget) are PRIMARY
            if use_context_features or context:
                raise  # Re-raise to trigger cold start fallback in route handler
            raise

    def _build_user_features_from_context(
        self,
        profile_id: str,
        context: Dict[str, Any]
    ) -> Optional[csr_matrix]:
        """Build user_features matrix combining profile_id features from training data (if exists) 
        + context features (age/hour/budget). All factors are PRIMARY and used together.
        Returns None if dataset doesn't know these features or if context is empty."""
        if self.dataset is None:
            return None
        
        age_group = context.get("age_group")
        preferred_time = context.get("preferred_time")
        gender = context.get("gender")
        budget_level = context.get("budget_level")
        
        # Age, time, and gender are REQUIRED - must have all three
        if not age_group or not preferred_time or not gender:
            return None
        
        # Start with features from training data (if profile_id exists in users_df)
        features = []
        if hasattr(self, 'users_df') and self.users_df is not None:
            profile_info = self.users_df[self.users_df["user_id"] == profile_id]
            if not profile_info.empty:
                # Get all features from training data for this profile
                row = profile_info.iloc[0]
                if "age_group" in self.users_df.columns and pd.notna(row.get("age_group")):
                    # Use context age_group instead of training data age_group (context is primary)
                    pass  # Skip training age_group, use context instead
                if "gender_f" in self.users_df.columns and pd.notna(row.get("gender_f")):
                    # Use context gender instead of training data gender_f (context is primary)
                    pass  # Skip training gender_f, use context instead
                if "budget_tier" in self.users_df.columns and pd.notna(row.get("budget_tier")):
                    # Use context budget_level if provided, otherwise use training data budget_tier
                    if budget_level:
                        pass  # Skip training budget_tier, use context instead
                    else:
                        features.append(str(row["budget_tier"]))
                if "order_time_tier" in self.users_df.columns and pd.notna(row.get("order_time_tier")):
                    # Use context preferred_time instead of training data order_time_tier (context is primary)
                    pass  # Skip training order_time_tier, use context instead
                if "job" in self.users_df.columns and pd.notna(row.get("job")):
                    features.append(str(row["job"]))
        
        # Add context features (age/hour/gender/budget) - these are PRIMARY and override training data
        features.append(age_group)  # e.g., "age_18_25", "age_26_35", "age_36_up"
        
        # Convert gender to gender_f format (dataset uses "gender:male", "gender:female")
        gender_f = f"gender:{gender}"
        features.append(gender_f)
        
        # Convert preferred_time (morning, lunch, etc.) to order_time_tier format
        # Dataset uses "order_time_morning", "order_time_lunch", etc.
        order_time_tier = f"order_time_{preferred_time}"
        features.append(order_time_tier)
        
        if budget_level:
            # Map budget_level to budget_tier format (dataset may use "budget_low", "budget_medium", "budget_high")
            budget_tier = f"budget_{budget_level}" if budget_level in ["low", "medium", "high"] else None
            if budget_tier:
                features.append(budget_tier)
        
        if not features:
            return None
        
        # Try to build user_features for this profile_id with combined features
        # Dataset must know these feature strings (from fit/fit_partial during training)
        try:
            user_features_list = [(profile_id, features)]
            return self.lightfm_wrapper.build_user_features(user_features_list)
        except Exception:
            # If dataset doesn't know these features, return None to use default user_features
            # This can happen if features weren't seen during training
            return None

    def _get_ordered_items(self, profile_id: str) -> List[int]:
        """Get list of items that profile has already ordered (data schema uses 'user_id' column for profile ID)."""
        # This should be implemented based on interaction data
        # For now, return empty list - subclasses can override
        return []

    def cold_start_recommend(
        self,
        profile_id: str,
        k: int = 5,
        rules: Optional[Dict[str, List[str]]] = None,
        context: Optional[Dict[str, Any]] = None,
    ) -> List[int]:
        """Cold start recommendations. context may include age_group, budget_level, preferred_time."""
        # Default implementation - subclasses should override
        logger.warning(f"Cold start not implemented for {self.model_name}, using regular recommend")
        return self.recommend(profile_id, k)

