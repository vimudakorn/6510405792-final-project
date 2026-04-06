package usecase

import "context"

// RecommendationUsecase handles dataset upload and training triggers for recommendation.
type RecommendationUsecase interface {
	// UploadAndTrainNewModel uploads datasets and triggers training of a new model.
	UploadAndTrainNewModel(ctx context.Context) error
}

