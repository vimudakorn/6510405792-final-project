package repository

import (
	"context"
	"errors"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	domainrepo "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type RiderReviewRepositoryImpl struct {
	db *gorm.DB
}

func NewRiderReviewRepositoryImpl(db *gorm.DB) domainrepo.RiderReviewRepository {
	return &RiderReviewRepositoryImpl{db: db}
}

func (r *RiderReviewRepositoryImpl) Create(ctx context.Context, review *entity.RiderReview) error {
	db := database.GetDB(ctx, r.db)
	review.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(review).Error
}

func (r *RiderReviewRepositoryImpl) FindByOrderAndReviewer(ctx context.Context, orderID int64, reviewerProfileID uuid.UUID) (*entity.RiderReview, error) {
	db := database.GetDB(ctx, r.db)
	existing := &entity.RiderReview{}
	err := db.WithContext(ctx).
		Where("order_id = ? AND reviewer_profile_id = ?", orderID, reviewerProfileID).
		First(existing).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return existing, nil
}

func (r *RiderReviewRepositoryImpl) GetRiderRatingStats(ctx context.Context, riderID int64) (avg float64, count int64, err error) {
	db := database.GetDB(ctx, r.db)

	type row struct {
		Avg   *float64
		Count int64
	}
	var out row

	if err := db.WithContext(ctx).
		Model(&entity.RiderReview{}).
		Select("AVG(stars) AS avg, COUNT(*) AS count").
		Where("rider_id = ? AND active = ?", riderID, true).
		Scan(&out).Error; err != nil {
		return 0, 0, err
	}

	if out.Avg != nil {
		avg = *out.Avg
	}
	return avg, out.Count, nil
}
