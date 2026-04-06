"""Wrapper for LightFM operations"""
import numpy as np
from typing import List, Optional, Tuple
from scipy.sparse import csr_matrix
from lightfm import LightFM
from lightfm.data import Dataset

import logging

logger = logging.getLogger(__name__)


class LightFMWrapper:
    """Wrapper class for LightFM operations to standardize the interface"""
    
    def __init__(self):
        self.dataset: Optional[Dataset] = None
        self.model: Optional[LightFM] = None
        
    def create_dataset(self) -> Dataset:
        """Create a new LightFM Dataset"""
        self.dataset = Dataset()
        return self.dataset
    
    def fit_dataset(
        self,
        user_ids: List[int],
        item_ids: List[int],
        user_features: Optional[List[str]] = None,
        item_features: Optional[List[str]] = None
    ):
        """Fit dataset with user and item IDs and features"""
        if self.dataset is None:
            self.dataset = Dataset()
        
        self.dataset.fit(
            users=user_ids,
            items=item_ids,
            user_features=user_features,
            item_features=item_features
        )
    
    def fit_partial_dataset(
        self,
        user_features: Optional[List[str]] = None,
        item_features: Optional[List[str]] = None
    ):
        """Partially fit dataset with additional features"""
        if self.dataset is None:
            raise ValueError("Dataset must be created before fit_partial")
        
        self.dataset.fit_partial(
            user_features=user_features,
            item_features=item_features
        )
    
    def build_interactions(
        self,
        interactions: List[Tuple[int, int, float]]
    ) -> Tuple[csr_matrix, csr_matrix]:
        """Build interaction matrix from list of (user_id, item_id, rating) tuples"""
        if self.dataset is None:
            raise ValueError("Dataset must be fitted before building interactions")
        
        return self.dataset.build_interactions(interactions)
    
    def build_user_features(
        self,
        user_features: List[Tuple[int, List[str]]]
    ) -> csr_matrix:
        """Build user features matrix"""
        if self.dataset is None:
            raise ValueError("Dataset must be fitted before building user features")
        
        return self.dataset.build_user_features(user_features)
    
    def build_item_features(
        self,
        item_features: List[Tuple[int, List[str]]]
    ) -> csr_matrix:
        """Build item features matrix"""
        if self.dataset is None:
            raise ValueError("Dataset must be fitted before building item features")
        
        return self.dataset.build_item_features(item_features)
    
    def create_model(
        self,
        loss: str = "warp",
        learning_rate: float = 0.05,
        no_components: int = 20,
        item_alpha: float = 0.0,
        user_alpha: float = 0.0,
        random_state: Optional[int] = None
    ) -> LightFM:
        """Create a new LightFM model"""
        self.model = LightFM(
            loss=loss,
            learning_rate=learning_rate,
            no_components=no_components,
            item_alpha=item_alpha,
            user_alpha=user_alpha,
            random_state=random_state
        )
        return self.model
    
    def train_model(
        self,
        interactions: csr_matrix,
        user_features: Optional[csr_matrix] = None,
        item_features: Optional[csr_matrix] = None,
        epochs: int = 30,
        num_threads: int = 4,
        verbose: bool = False
    ):
        """Train the model"""
        if self.model is None:
            raise ValueError("Model must be created before training")
        
        self.model.fit(
            interactions,
            user_features=user_features,
            item_features=item_features,
            epochs=epochs,
            num_threads=num_threads,
            verbose=verbose
        )
    
    def predict(
        self,
        profile_id: int | str,
        item_ids: Optional[np.ndarray] = None,
        user_features: Optional[csr_matrix] = None,
        item_features: Optional[csr_matrix] = None
    ) -> np.ndarray:
        """Predict scores for a profile (dataset mapping uses profile ID as key)."""
        if self.model is None:
            raise ValueError("Model must be trained before prediction")
        if self.dataset is None:
            raise ValueError("Dataset is required for prediction")

        # Get profile internal ID (dataset mapping[0] is profile_id -> internal_idx)
        profile_mapping = self.dataset.mapping()[0]
        if profile_id not in profile_mapping:
            raise ValueError(f"Profile ID {profile_id} not found in dataset")

        user_internal_id = profile_mapping[profile_id]
        
        # Get item IDs if not provided
        if item_ids is None:
            n_items = self.dataset.interactions_shape()[1]
            item_ids = np.arange(n_items)
        
        # Predict scores
        scores = self.model.predict(
            user_ids=user_internal_id,
            item_ids=item_ids,
            user_features=user_features,
            item_features=item_features
        )
        
        return scores
    
    def recommend(
        self,
        profile_id: int | str,
        k: int = 5,
        user_features: Optional[csr_matrix] = None,
        item_features: Optional[csr_matrix] = None,
        exclude_items: Optional[List[int]] = None,
        candidate_item_ids: Optional[List[int]] = None,
    ) -> List[int]:
        """Get top-k recommendations for a profile.
        If candidate_item_ids is provided, only items in that set (and in dataset mapping) are considered.
        """
        item_mapping = self.dataset.mapping()[2]  # raw_id -> internal_id
        internal_to_item = {v: k for k, v in item_mapping.items()}
        n_items = self.dataset.interactions_shape()[1]

        if candidate_item_ids:
            # Use only candidates that exist in dataset
            internal_indices = [
                item_mapping[raw_id]
                for raw_id in candidate_item_ids
                if raw_id in item_mapping
            ]
            if not internal_indices:
                return []
            item_ids = np.array(internal_indices)
        else:
            item_ids = np.arange(n_items)

        scores = self.predict(
            profile_id=profile_id,
            item_ids=item_ids,
            user_features=user_features,
            item_features=item_features
        )

        if exclude_items:
            exclude_internal = set(
                item_mapping[raw_id]
                for raw_id in exclude_items
                if raw_id in item_mapping
            )
            for pos, internal_idx in enumerate(item_ids):
                if internal_idx in exclude_internal:
                    scores[pos] = -np.inf

        # For candidate mode, item_ids are internal indices; map back to raw
        top_positions = np.argsort(-scores)[:k]
        if candidate_item_ids:
            recommended_ids = [internal_to_item[item_ids[i]] for i in top_positions]
        else:
            recommended_ids = [internal_to_item[i] for i in top_positions]

        return recommended_ids
    
    def get_interactions_shape(self) -> Tuple[int, int]:
        """Get the shape of the interactions matrix"""
        if self.dataset is None:
            raise ValueError("Dataset must be created")
        return self.dataset.interactions_shape()
    
    def get_mappings(self) -> Tuple[dict, dict, dict]:
        """Get user, item, and feature mappings"""
        if self.dataset is None:
            raise ValueError("Dataset must be created")
        return self.dataset.mapping()

