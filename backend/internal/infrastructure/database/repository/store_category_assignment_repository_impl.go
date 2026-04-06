package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type StoreCategoryAssignmentRepositoryImpl struct {
	db *gorm.DB
}

func NewStoreCategoryAssignmentRepositoryImpl(db *gorm.DB) repository.StoreCategoryAssignmentRepository {
	return &StoreCategoryAssignmentRepositoryImpl{db: db}
}

// Create implements repository.StoreCategoryAssignmentRepository.
func (s *StoreCategoryAssignmentRepositoryImpl) Create(ctx context.Context, storeCategoryAssign *entity.StoreCategoryAssignment) error {
	db := database.GetDB(ctx, s.db)
	storeCategoryAssign.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(&storeCategoryAssign).Error
}

// HardDeleteAssignmentByStoreID implements repository.StoreCategoryAssignmentRepository.
func (s *StoreCategoryAssignmentRepositoryImpl) HardDeleteAssignmentByStoreID(ctx context.Context, storeID int64) error {
	db := database.GetDB(ctx, s.db)
	return db.WithContext(ctx).Unscoped().Where("store_id = ?", storeID).Delete(&entity.StoreCategoryAssignment{}).Error
}
