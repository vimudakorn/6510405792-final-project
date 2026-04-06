package service

import "context"

// RecommendationClientService is a client for the external recommendation service.
type RecommendationClientService interface {
	UploadDataset(ctx context.Context, filename string, data []byte, contentType string) error
	UploadDatasetBatch(ctx context.Context, files []DatasetUploadFile, autoTrain bool) error
	GetMenuRecommendations(ctx context.Context, profileID string, k int, candidateMenuIDs []int64, age, hour *int, gender string) ([]int64, error)
	GetRestaurantRecommendations(ctx context.Context, profileID string, k int, candidateStoreIDs []int64, age, hour *int, gender string) ([]int64, error)
}

type DatasetUploadFile struct {
	Filename    string
	ContentType string
	Data        []byte
}
