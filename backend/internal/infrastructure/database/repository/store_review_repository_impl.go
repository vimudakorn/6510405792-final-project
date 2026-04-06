package repository

import (
	"context"
	"errors"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	domainrepo "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
	"gorm.io/gorm"
)

type StoreReviewRepositoryImpl struct {
	db *gorm.DB
}

func NewStoreReviewRepositoryImpl(db *gorm.DB) domainrepo.StoreReviewRepository {
	return &StoreReviewRepositoryImpl{db: db}
}

func (r *StoreReviewRepositoryImpl) getQueryParser() *utils.QueryParser {
	return utils.NewQueryParser()
}

func (r *StoreReviewRepositoryImpl) Create(ctx context.Context, review *entity.StoreReview) error {
	db := database.GetDB(ctx, r.db)
	review.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(review).Error
}

func (r *StoreReviewRepositoryImpl) FindByOrderAndReviewer(ctx context.Context, orderID int64, reviewerProfileID uuid.UUID) (*entity.StoreReview, error) {
	db := database.GetDB(ctx, r.db)
	existing := &entity.StoreReview{}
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

func (r *StoreReviewRepositoryImpl) GetStoreRatingStats(ctx context.Context, storeID int64) (avg float64, count int64, err error) {
	db := database.GetDB(ctx, r.db)

	type row struct {
		Avg   *float64
		Count int64
	}
	var out row

	if err := db.WithContext(ctx).
		Model(&entity.StoreReview{}).
		Select("AVG(stars) AS avg, COUNT(*) AS count").
		Where("store_id = ? AND active = ?", storeID, true).
		Scan(&out).Error; err != nil {
		return 0, 0, err
	}

	if out.Avg != nil {
		avg = *out.Avg
	}
	return avg, out.Count, nil
}

func (r *StoreReviewRepositoryImpl) GetStoreRatingBreakdown(ctx context.Context, storeID int64) (star1, star2, star3, star4, star5 int64, err error) {
	db := database.GetDB(ctx, r.db)

	type row struct {
		Stars int64
		Count int64
	}

	var rows []row
	if err := db.WithContext(ctx).
		Model(&entity.StoreReview{}).
		Select("stars, COUNT(*) AS count").
		Where("store_id = ? AND active = ?", storeID, true).
		Group("stars").
		Scan(&rows).Error; err != nil {
		return 0, 0, 0, 0, 0, err
	}

	for _, r := range rows {
		switch r.Stars {
		case 1:
			star1 = r.Count
		case 2:
			star2 = r.Count
		case 3:
			star3 = r.Count
		case 4:
			star4 = r.Count
		case 5:
			star5 = r.Count
		}
	}

	return star1, star2, star3, star4, star5, nil
}

func (r *StoreReviewRepositoryImpl) FindByStoreIDWithOffsetPagination(ctx context.Context, storeID int64, options *offset_pagination.PageOptionsDto) ([]*entity.StoreReview, int64, error) {
	db := database.GetDB(ctx, r.db)
	reviews := []*entity.StoreReview{}
	var totalCount int64

	query := db.WithContext(ctx).
		Model(&entity.StoreReview{}).
		Where("store_id = ? AND active = ?", storeID, true)

	// Apply search/filter query (q=...) if provided (supports AND ',', OR '|', operators =, <>, >, <, >=, <=, ~, ~*)
	if options != nil && options.HasQuery() {
		queryParser := r.getQueryParser()
		groups, err := queryParser.ParseQuery(*options.GetQuery())
		if err != nil {
			return nil, 0, err
		}
		if len(groups) > 0 {
			whereClause, args := queryParser.BuildGORMWhere(groups)
			if whereClause != "" {
				query = query.Where(whereClause, args...)
			}
		}
	}

	// Count total records (with filters applied)
	if err := query.Count(&totalCount).Error; err != nil {
		return nil, 0, err
	}

	// Apply pagination + preload + ordering for actual fetch
	query = query.
		Preload("Profile").
		Order("store_reviews.created_at DESC").
		Offset(options.GetOffset()).
		Limit(options.GetSize())

	if err := query.Find(&reviews).Error; err != nil {
		return nil, 0, err
	}
	return reviews, totalCount, nil
}
