package repository

import (
	"context"
	"errors"
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"gorm.io/gorm"
	"gorm.io/gorm/clause"
)

type OpenTimeRepositoryImpl struct {
	db *gorm.DB
}

func NewOpenTimeRepositoryImpl(db *gorm.DB) repository.OpenTimeRepository {
	return &OpenTimeRepositoryImpl{db: db}
}

// CreateOrUpdateOpenTime implements repository.OpenTimeRepository.
func (o *OpenTimeRepositoryImpl) CreateOpenTime(ctx context.Context, openTime *entity.OpenTime) error {
	db := database.GetDB(ctx, o.db)

	// validate day_of_week in range [1,7]: 1=Monday, 7=Sunday
	if openTime.DayOfWeek < 1 || openTime.DayOfWeek > 7 {
		return exceptions.NewBadRequestError(constants.MsgBadRequest)
	}

	openTime.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(openTime).Error
}

// FindByDayOfWeekAndStoreID implements repository.OpenTimeRepository.
func (o *OpenTimeRepositoryImpl) FindByDayOfWeekAndStoreID(ctx context.Context, dayOfWeek int64, storeID int64) (*entity.OpenTime, error) {
	openTime := &entity.OpenTime{}
	db := database.GetDB(ctx, o.db)
	query := db.WithContext(ctx).Where("store_id = ?", storeID)
	if dayOfWeek == 7 {
		// Legacy compatibility: Sunday might be stored as 0 in old data.
		query = query.Where("day_of_week IN ?", []int64{7, 0})
	} else {
		query = query.Where("day_of_week = ?", dayOfWeek)
	}
	err := query.First(openTime).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}

	return openTime, nil
}

func (o *OpenTimeRepositoryImpl) UpdateOpenTime(
	ctx context.Context,
	openTime *entity.OpenTime,
) error {
	db := database.GetDB(ctx, o.db)

	// validate day_of_week in range [1,7]: 1=Monday, 7=Sunday
	if openTime.DayOfWeek < 1 || openTime.DayOfWeek > 7 {
		return exceptions.NewBadRequestError(constants.MsgInvalidDayOfWeek)
	}

	// validate open-close logic
	if err := validateOpenClose(openTime.Open, openTime.Close); err != nil {
		return err
	}

	// get existing record (for version + preserve fields)
	existing := &entity.OpenTime{}
	if err := db.WithContext(ctx).
		Where("open_time_id = ?", openTime.OpenTimeID).
		First(existing).Error; err != nil {

		if errors.Is(err, gorm.ErrRecordNotFound) {
			return exceptions.NewNotFoundError(constants.MsgOpenTimeNotFound)
		}
		return err
	}

	// update only allowed fields
	existing.Open = openTime.Open
	existing.Close = openTime.Close
	existing.DayOfWeek = openTime.DayOfWeek
	existing.SetUpdatedBy(ctx)

	// optimistic locking using version
	result := db.WithContext(ctx).
		Model(existing).
		Where(
			"open_time_id = ? AND version = ?",
			existing.OpenTimeID,
			existing.Version,
		).
		Save(existing)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		// version mismatch (concurrent update) or record removed
		return exceptions.NewConflictError(constants.MsgOpenTimeVersionConflict)
	}

	return nil
}

func validateOpenClose(open, close *time.Time) error {
	if open != nil && close != nil {
		if !open.Before(*close) {
			return exceptions.NewBadRequestError(constants.MsgInvalidOpenCloseTime)
		}
		return nil
	}

	if open == nil && close == nil {
		return nil
	}

	return exceptions.NewBadRequestError(constants.MsgInvalidOpenCloseTime)
}

// UpsertOpenTime implements repository.OpenTimeRepository.
func (o *OpenTimeRepositoryImpl) UpsertOpenTime(ctx context.Context, openTime *entity.OpenTime) error {
	db := database.GetDB(ctx, o.db)
	return db.Clauses(clause.OnConflict{
		Columns: []clause.Column{
			{Name: "store_id"},
			{Name: "day_of_week"},
		},
	}).Create(openTime).Error
}
