package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type RiderReviewRepository interface {
	Create(ctx context.Context, review *entity.RiderReview) error
	FindByOrderAndReviewer(ctx context.Context, orderID int64, reviewerProfileID uuid.UUID) (*entity.RiderReview, error)
	GetRiderRatingStats(ctx context.Context, riderID int64) (avg float64, count int64, err error)
}
