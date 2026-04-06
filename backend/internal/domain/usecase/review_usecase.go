package usecase

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type ReviewUsecase interface {
	CreateStoreReview(ctx context.Context, req *model.CreateStoreReviewRequest) (*model.CreateStoreReviewResponse, error)
	CreateRiderReview(ctx context.Context, req *model.CreateRiderReviewRequest) (*model.CreateRiderReviewResponse, error)
	FindStoreReviewPagination(ctx context.Context, req *model.FindStoreReviewPaginationRequest) (*model.FindStoreReviewPaginationResponse, error)
}
