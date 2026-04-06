package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
)

type StoreReviewRepository interface {
	Create(ctx context.Context, review *entity.StoreReview) error
	FindByOrderAndReviewer(ctx context.Context, orderID int64, reviewerProfileID uuid.UUID) (*entity.StoreReview, error)
	GetStoreRatingStats(ctx context.Context, storeID int64) (avg float64, count int64, err error)
	FindByStoreIDWithOffsetPagination(ctx context.Context, storeID int64, options *offset_pagination.PageOptionsDto) ([]*entity.StoreReview, int64, error)
	// GetStoreRatingBreakdown returns counts of reviews per star (1-5) for a store.
	GetStoreRatingBreakdown(ctx context.Context, storeID int64) (star1, star2, star3, star4, star5 int64, err error)
}
