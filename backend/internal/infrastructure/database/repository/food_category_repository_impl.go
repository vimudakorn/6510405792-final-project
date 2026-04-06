package repository

import (
	"context"
	"errors"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type FoodCategoryRepositoryImpl struct {
	db *gorm.DB
}

func NewFoodCategoryRepositoryImpl(db *gorm.DB) repository.FoodCategoryRepository {
	return &FoodCategoryRepositoryImpl{db: db}
}

// FindByFoodCategoryID implements repository.FoodCategoryRepository.
func (f *FoodCategoryRepositoryImpl) FindByFoodCategoryID(ctx context.Context, foodCategoryID int64) (*entity.FoodCategory, error) {
	foodCategory := &entity.FoodCategory{}
	db := database.GetDB(ctx, f.db)
	err := db.WithContext(ctx).Where("food_category_id = ?", foodCategory).First(foodCategory).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return foodCategory, nil
}

// CreateFoodCategory implements repository.FoodCategoryRepository.
func (f FoodCategoryRepositoryImpl) CreateFoodCategory(
	ctx context.Context,
	foodCategory *entity.FoodCategory,
) error {
	db := database.GetDB(ctx, f.db)
	foodCategory.SetAuditFields(ctx)

	return db.WithContext(ctx).Create(foodCategory).Error
}

// UpdateFoodCategory implements repository.FoodCategoryRepository.
func (f FoodCategoryRepositoryImpl) UpdateFoodCategory(
	ctx context.Context,
	foodCategory *entity.FoodCategory,
) error {
	db := database.GetDB(ctx, f.db)

	existing := &entity.FoodCategory{}
	if err := db.WithContext(ctx).
		Where("food_category_id = ?", foodCategory.FoodCategoryID).
		First(existing).Error; err != nil {

		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil
		}
		return err
	}

	// update audit fields
	existing.SetUpdatedBy(ctx)

	// optimistic locking with version
	result := db.WithContext(ctx).
		Model(existing).
		Where(
			"food_category_id = ? AND version = ?",
			existing.FoodCategoryID,
			existing.Version,
		).
		Save(existing)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // version mismatch or record not found
	}

	return nil
}

// HardDelete implements repository.FoodCategoryRepository.
func (f FoodCategoryRepositoryImpl) HardDelete(
	ctx context.Context,
	foodCategoryID int64,
) error {
	db := database.GetDB(ctx, f.db)

	return db.WithContext(ctx).
		Unscoped().
		Where("food_category_id = ?", foodCategoryID).
		Delete(&entity.FoodCategory{}).
		Error
}
