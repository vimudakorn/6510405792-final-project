package repository

import (
	"context"
	"errors"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type AttributeRepositoryImpl struct {
	db *gorm.DB
}

func NewAttributeRepositoryImpl(db *gorm.DB) repository.AttributeRepository {
	return &AttributeRepositoryImpl{db: db}
}

// CreateAttribute implements repository.AttributeRepository.
func (a *AttributeRepositoryImpl) CreateAttribute(ctx context.Context, attr *entity.Attribute) (*entity.Attribute, error) {
	db := database.GetDB(ctx, a.db)
	attr.SetAuditFields(ctx)
	if err := db.WithContext(ctx).Create(attr).Error; err != nil {
		return nil, err
	}
	return attr, nil
}

// DeleteAttributeByID implements repository.AttributeRepository.
func (a *AttributeRepositoryImpl) DeleteAttributeByID(ctx context.Context, attributeID int64) error {
	db := database.GetDB(ctx, a.db)
	// Q: should i change to updates active = false instead?
	return db.WithContext(ctx).Where("attribute_id = ?", attributeID).Delete(&entity.Attribute{}).Error
}

// FindAttributeByIDAndMenuID implements repository.AttributeRepository.
func (a *AttributeRepositoryImpl) FindAttributeByIDAndMenuID(ctx context.Context, attributeID int64, menuID int64) (*entity.Attribute, error) {
	attr := &entity.Attribute{}
	db := database.GetDB(ctx, a.db)
	err := db.WithContext(ctx).Where("attribute_id = ? AND menu_id = ?", attributeID, menuID).First(attr).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, nil
	}
	return attr, err
}

// FindAttributesByMenuID implements repository.AttributeRepository.
func (a *AttributeRepositoryImpl) FindAttributesByMenuID(ctx context.Context, menuID int64) ([]*entity.Attribute, error) {
	var attrs []*entity.Attribute
	db := database.GetDB(ctx, a.db)
	err := db.WithContext(ctx).Preload("AttributeValues").Where("menu_id = ?", menuID).Find(&attrs).Error
	return attrs, err
}

// // UpdateAttribute implements repository.AttributeRepository.
// func (a *AttributeRepositoryImpl) UpdateAttribute(ctx context.Context, attr *entity.Attribute) (*entity.Attribute, error) {
// 	db := database.GetDB(ctx, a.db)

// 	// update fields by map
// 	data := map[string]interface{}{
// 		"topic":          attr.Topic,
// 		"is_required":    attr.IsRequired,
// 		"is_multiple":    attr.IsMultiple,
// 		"selected_count": attr.SelectedCount,
// 	}
// 	temp := entity.Attribute{}
// 	temp.SetUpdatedBy(ctx)
// 	if temp.UpdatedBy != nil {
// 		data["updated_by"] = temp.UpdatedBy
// 	}

// 	if err := db.WithContext(ctx).Model(&entity.Attribute{AttributeID: attr.AttributeID}).Updates(data).Error; err != nil {
// 		return nil, err
// 	}
// 	// return fresh
// 	return a.FindAttributeByIDAndMenuID(ctx, attr.AttributeID, attr.MenuID)
// }

// UpdateAttribute implements repository.AttributeRepository.
func (a *AttributeRepositoryImpl) UpdateAttribute(ctx context.Context, attr *entity.Attribute) (*entity.Attribute, error) {
	db := database.GetDB(ctx, a.db)

	// Get existing attribute to preserve other fields and get version
	existing := &entity.Attribute{}
	if err := db.WithContext(ctx).Where("attribute_id = ?", attr.AttributeID).First(existing).Error; err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}

	// Update only the fields that are provided
	existing.Topic = attr.Topic
	existing.IsRequired = attr.IsRequired
	existing.IsMultiple = attr.IsMultiple
	existing.SelectedCount = attr.SelectedCount
	existing.SetUpdatedBy(ctx)

	// Use Save with WHERE clause for optimistic locking using version
	result := db.WithContext(ctx).Model(existing).
		Where("attribute_id = ? AND version = ?", existing.AttributeID, existing.Version).
		Save(existing)

	if result.Error != nil {
		return nil, result.Error
	}

	if result.RowsAffected == 0 {
		return nil, gorm.ErrRecordNotFound // Version mismatch or record not found
	}

	// return fresh
	return a.FindAttributeByIDAndMenuID(ctx, attr.AttributeID, attr.MenuID)
}
