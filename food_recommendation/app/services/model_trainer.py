"""Model training service"""
from typing import Dict, Any, Optional
import logging
from scipy.sparse import csr_matrix
from lightfm.evaluation import precision_at_k, recall_at_k, auc_score
from lightfm.cross_validation import random_train_test_split

from app.services.menu_recommender import MenuRecommender
from app.services.restaurant_recommender import RestaurantRecommender
from app.services.raw_dataset import RawDataset
from app.core.data_loader import DataLoader

logger = logging.getLogger(__name__)


class ModelTrainer:
    """Service for training recommendation models"""
    
    def __init__(self):
        self.menu_recommender = MenuRecommender()
        self.restaurant_recommender = RestaurantRecommender()
        self.data_loader = DataLoader()
    
    def train_menu_model(
        self,
        epochs: int = 30,
        loss: str = "warp",
        learning_rate: float = 0.05,
        num_components: int = 20,
        num_threads: int = 4,
        evaluate: bool = True,
        dataset_timestamp: Optional[str] = None,
    ) -> Dict[str, Any]:
        """Train the menu recommendation model (from parquet when dataset_timestamp is set)."""
        logger.info("Starting menu model training...")
        
        try:
            # Train the model
            self.menu_recommender.train(
                epochs=epochs,
                loss=loss,
                learning_rate=learning_rate,
                num_components=num_components,
                num_threads=num_threads,
                dataset_timestamp=dataset_timestamp,
            )
            
            # Save the model
            metadata = {
                "epochs": epochs,
                "loss": loss,
                "learning_rate": learning_rate,
                "num_components": num_components
            }
            self.menu_recommender.save_model(metadata=metadata)
            
            result = {
                "status": "success",
                "model_name": "menu",
                "message": "Menu model trained successfully",
                "metadata": metadata
            }
            
            # Evaluate if requested (use same dataset snapshot when training from parquet)
            if evaluate:
                metrics = self._evaluate_menu_model(dataset_timestamp=dataset_timestamp)
                result["metrics"] = metrics
            
            logger.info("Menu model training completed successfully")
            return result
            
        except Exception as e:
            logger.error(f"Error training menu model: {e}")
            return {
                "status": "error",
                "model_name": "menu",
                "message": str(e)
            }
    
    def train_restaurant_model(
        self,
        epochs: int = 30,
        loss: str = "warp",
        learning_rate: float = 0.05,
        num_components: int = 20,
        num_threads: int = 4,
        evaluate: bool = True,
        dataset_timestamp: Optional[str] = None,
    ) -> Dict[str, Any]:
        """Train the restaurant recommendation model (from parquet when dataset_timestamp is set)."""
        logger.info("Starting restaurant model training...")
        
        try:
            # Train the model
            self.restaurant_recommender.train(
                epochs=epochs,
                loss=loss,
                learning_rate=learning_rate,
                num_components=num_components,
                num_threads=num_threads,
                dataset_timestamp=dataset_timestamp,
            )
            
            # Save the model
            metadata = {
                "epochs": epochs,
                "loss": loss,
                "learning_rate": learning_rate,
                "num_components": num_components
            }
            self.restaurant_recommender.save_model(metadata=metadata)
            
            result = {
                "status": "success",
                "model_name": "restaurant",
                "message": "Restaurant model trained successfully",
                "metadata": metadata
            }
            
            # Evaluate if requested (use same dataset snapshot when training from parquet)
            if evaluate:
                metrics = self._evaluate_restaurant_model(dataset_timestamp=dataset_timestamp)
                result["metrics"] = metrics
            
            logger.info("Restaurant model training completed successfully")
            return result
            
        except Exception as e:
            logger.error(f"Error training restaurant model: {e}")
            return {
                "status": "error",
                "model_name": "restaurant",
                "message": str(e)
            }
    
    def _evaluate_menu_model(
        self, k: int = 5, dataset_timestamp: Optional[str] = None
    ) -> Dict[str, float]:
        """Evaluate menu model performance using parquet (same snapshot as training when provided)."""
        try:
            if not dataset_timestamp:
                dataset_timestamp = RawDataset().get_latest_complete_timestamp()
            if not dataset_timestamp:
                return {}
            self.menu_recommender.load_data(dataset_timestamp=dataset_timestamp)
            self.menu_recommender.setup_dataset()
            interactions_df = self.menu_recommender.interactions_df
            menu_df = self.menu_recommender.menu_df
            users_df = self.menu_recommender.users_df

            # Build interaction matrix with full item set (match training shape)
            menu_ids = menu_df["menu_id"].unique().tolist()
            interactions, _, _ = self.data_loader.build_interaction_matrix(
                interactions_df,
                user_id_col="user_id",
                item_id_col="menu_id",
                rating_col="rating",
                item_ids=menu_ids,
            )

            # Split train/test
            train, test = self.data_loader.split_train_test(interactions)

            # Filter users to only include those with interactions
            valid_user_ids = set(interactions_df["user_id"].unique())
            filtered_users_df = users_df[users_df["user_id"].isin(valid_user_ids)]
            
            # Get features
            user_features_list = self.data_loader.get_user_features_list(filtered_users_df)
            item_features_list = self.data_loader.get_menu_features_list(menu_df)
            
            # Build feature matrices
            user_features = self.menu_recommender.lightfm_wrapper.build_user_features(
                user_features_list
            )
            item_features = self.menu_recommender.lightfm_wrapper.build_item_features(
                item_features_list
            )
            
            # Evaluate
            precision = precision_at_k(
                self.menu_recommender.model,
                test,
                train_interactions=train,
                user_features=user_features,
                item_features=item_features,
                k=k
            ).mean()
            
            recall = recall_at_k(
                self.menu_recommender.model,
                test,
                train_interactions=train,
                user_features=user_features,
                item_features=item_features,
                k=k
            ).mean()
            
            try:
                auc = auc_score(
                    self.menu_recommender.model,
                    test,
                    train_interactions=train,
                    user_features=user_features,
                    item_features=item_features
                ).mean()
            except:
                auc = None
            
            return {
                f"precision@{k}": float(precision),
                f"recall@{k}": float(recall),
                "auc": float(auc) if auc is not None else None
            }
        except Exception as e:
            logger.error(f"Error evaluating menu model: {e}")
            return {}
    
    def _evaluate_restaurant_model(
        self, k: int = 5, dataset_timestamp: Optional[str] = None
    ) -> Dict[str, float]:
        """Evaluate restaurant model performance using parquet (same snapshot as training when provided)."""
        try:
            if not dataset_timestamp:
                dataset_timestamp = RawDataset().get_latest_complete_timestamp()
            if not dataset_timestamp:
                return {}
            # Load data and refit dataset so feature matrices match
            self.restaurant_recommender.load_data(dataset_timestamp=dataset_timestamp)
            self.restaurant_recommender.setup_dataset()
            interactions_df = self.restaurant_recommender.interactions_df
            store_ids = self.restaurant_recommender.restaurant_df["store_id"].unique().tolist()

            # Build interaction matrix with full item set (match training shape)
            interactions, _, _ = self.data_loader.build_interaction_matrix(
                interactions_df,
                user_id_col="user_id",
                item_id_col="store_id",
                rating_col="rating",
                item_ids=store_ids,
            )
            
            # Split train/test
            train, test = self.data_loader.split_train_test(interactions)
            
            # Get features (already filtered in get_user_features_list)
            user_features_list = self.restaurant_recommender.get_user_features_list()
            item_features_list = self.restaurant_recommender.get_item_features_list()
            
            # Build feature matrices
            user_features = self.restaurant_recommender.lightfm_wrapper.build_user_features(
                user_features_list
            )
            item_features = self.restaurant_recommender.lightfm_wrapper.build_item_features(
                item_features_list
            )
            
            # Evaluate
            precision = precision_at_k(
                self.restaurant_recommender.model,
                test,
                train_interactions=train,
                user_features=user_features,
                item_features=item_features,
                k=k
            ).mean()
            
            recall = recall_at_k(
                self.restaurant_recommender.model,
                test,
                train_interactions=train,
                user_features=user_features,
                item_features=item_features,
                k=k
            ).mean()
            
            try:
                auc = auc_score(
                    self.restaurant_recommender.model,
                    test,
                    train_interactions=train,
                    user_features=user_features,
                    item_features=item_features
                ).mean()
            except:
                auc = None
            
            return {
                f"precision@{k}": float(precision),
                f"recall@{k}": float(recall),
                "auc": float(auc) if auc is not None else None
            }
        except Exception as e:
            logger.error(f"Error evaluating restaurant model: {e}")
            return {}

