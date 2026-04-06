package repository

import (
	"context"
	"errors"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type StoreCategoryRepositoryImpl struct {
	db *gorm.DB
}

func NewStoreCategoryRepositoryImpl(db *gorm.DB) repository.StoreCategoryRepository {
	return StoreCategoryRepositoryImpl{db: db}
}

// FindAll returns all active store categories ordered by id.
func (s StoreCategoryRepositoryImpl) FindAll(ctx context.Context) ([]*entity.StoreCategory, error) {
	db := database.GetDB(ctx, s.db)
	var out []*entity.StoreCategory
	if err := db.WithContext(ctx).
		Where("active = ?", true).
		Order("store_category_id ASC").
		Find(&out).Error; err != nil {
		return nil, err
	}
	return out, nil
}

// FindByCategoryID implements repository.StoreCategoryRepository.
func (s StoreCategoryRepositoryImpl) FindByStoreCategoryID(ctx context.Context, categoryID int64) (*entity.StoreCategory, error) {
	storeCategory := &entity.StoreCategory{}
	db := database.GetDB(ctx, s.db)
	err := db.WithContext(ctx).Preload("StoreCategoryAssignment").Where("store_category_id = ?", categoryID).First(storeCategory).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}

	return storeCategory, nil
}

// CreateStoreCategory implements repository.StoreCategoryRepository.
func (s StoreCategoryRepositoryImpl) CreateStoreCategory(ctx context.Context, storeCategory *entity.StoreCategory) error {
	db := database.GetDB(ctx, s.db)
	storeCategory.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(storeCategory).Error
}

// UpdateStoreCategory implements repository.StoreCategoryRepository.
func (s StoreCategoryRepositoryImpl) UpdateStoreCategory(ctx context.Context, storeCategory *entity.StoreCategory) error {
	db := database.GetDB(ctx, s.db)
	existing := &entity.StoreCategory{}
	if err := db.WithContext(ctx).Where("store_category_id = ?", storeCategory.StoreCategoryID).First(existing).Error; err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil
		}
		return err
	}

	// Update only the fields that are provided
	existing.SetUpdatedBy(ctx)

	// Q: need to update version or not => cuz we create order can then calculate totalprice after that
	result := db.WithContext(ctx).Model(existing).
		Where("store_category_id = ? AND version = ?", existing.StoreCategoryID, existing.Version).
		Save(existing)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}
	return nil
}

// HardDelete implements repository.StoreCategoryRepository.
func (s StoreCategoryRepositoryImpl) HardDelete(ctx context.Context, storeCategoryID int64) error {
	db := database.GetDB(ctx, s.db)
	return db.WithContext(ctx).Unscoped().Where("store_category_id = ?", storeCategoryID).Delete(&entity.StoreCategory{}).Error
}
