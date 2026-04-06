package repository

import (
	"context"
	"errors"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type AttributeValueRepositoryImpl struct {
	db *gorm.DB
}

func NewAttributeValueRepositoryImpl(db *gorm.DB) repository.AttributeValueRepository {
	return &AttributeValueRepositoryImpl{db: db}
}

// CreateAttributeValue implements repository.AttributeValueRepository.
func (a *AttributeValueRepositoryImpl) CreateAttributeValue(ctx context.Context, attribureValue *entity.AttributeValue) (*entity.AttributeValue, error) {
	db := database.GetDB(ctx, a.db)
	attribureValue.SetAuditFields(ctx)
	if err := db.WithContext(ctx).Create(attribureValue).Error; err != nil {
		return nil, err
	}
	return attribureValue, nil
}

// DeleteAttributeValueByID implements repository.AttributeValueRepository.
func (a *AttributeValueRepositoryImpl) DeleteAttributeValueByID(ctx context.Context, attributeValueID int64) error {
	db := database.GetDB(ctx, a.db)
	return db.WithContext(ctx).Where("attribute_value_id = ?", attributeValueID).Delete(&entity.AttributeValue{}).Error
}

// FindAttributeValueByIDAndAttributeID implements repository.AttributeValueRepository.
func (a *AttributeValueRepositoryImpl) FindAttributeValueByIDAndAttributeID(ctx context.Context, attributeValueID int64, attributeID int64) (*entity.AttributeValue, error) {
	av := &entity.AttributeValue{}
	db := database.GetDB(ctx, a.db)
	err := db.WithContext(ctx).Where("attribute_value_id = ? AND attribute_id = ?", attributeValueID, attributeID).First(av).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, nil
	}
	return av, err
}

// FindAttributeValuesByAttributeID implements repository.AttributeValueRepository.
func (a *AttributeValueRepositoryImpl) FindAttributeValuesByAttributeID(ctx context.Context, attributeID int64) ([]*entity.AttributeValue, error) {
	var vals []*entity.AttributeValue
	db := database.GetDB(ctx, a.db)
	err := db.WithContext(ctx).Where("attribute_id = ?", attributeID).Find(&vals).Error
	return vals, err
}

// // UpdateAttributeValue implements repository.AttributeValueRepository.
//
//	func (a *AttributeValueRepositoryImpl) UpdateAttributeValue(ctx context.Context, attribureValue *entity.AttributeValue) (*entity.AttributeValue, error) {
//		db := database.GetDB(ctx, a.db)
//		data := map[string]interface{}{
//			"topic": attribureValue.Topic,
//			"price": attribureValue.Price,
//		}
//		temp := entity.AttributeValue{}
//		temp.SetUpdatedBy(ctx)
//		if temp.UpdatedBy != nil {
//			data["updated_by"] = temp.UpdatedBy
//		}
//		if err := db.WithContext(ctx).Model(&entity.AttributeValue{AttributeValueID: attribureValue.AttributeValueID}).Updates(data).Error; err != nil {
//			return nil, err
//		}
//		return a.FindAttributeValueByIDAndAttributeID(ctx, attribureValue.AttributeValueID, attribureValue.AttributeID)
//	}
//
// UpdateAttributeValue implements repository.AttributeValueRepository.
func (a *AttributeValueRepositoryImpl) UpdateAttributeValue(ctx context.Context, attributeValue *entity.AttributeValue) (*entity.AttributeValue, error) {
	db := database.GetDB(ctx, a.db)

	existing := &entity.AttributeValue{}
	if err := db.WithContext(ctx).Where("attribute_value_id = ?", attributeValue.AttributeValueID).First(existing).Error; err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}

	// Update only the fields that are provided
	existing.Topic = attributeValue.Topic
	existing.Price = attributeValue.Price
	existing.SetUpdatedBy(ctx)

	// Use Save with WHERE clause for optimistic locking using version
	result := db.WithContext(ctx).Model(existing).
		Where("attribute_value_id = ? AND version = ?", existing.AttributeValueID, existing.Version).
		Save(existing)

	if result.Error != nil {
		return nil, result.Error
	}

	if result.RowsAffected == 0 {
		return nil, gorm.ErrRecordNotFound
	}

	// return fresh
	return a.FindAttributeValueByIDAndAttributeID(ctx, attributeValue.AttributeID, attributeValue.AttributeValueID)
}

// FindAttributeValueByID implements repository.AttributeValueRepository.
func (a *AttributeValueRepositoryImpl) FindAttributeValueByID(ctx context.Context, attributeValueID int64) (*entity.AttributeValue, error) {
	av := &entity.AttributeValue{}
	db := database.GetDB(ctx, a.db)
	err := db.WithContext(ctx).Where("attribute_value_id = ? ", attributeValueID).First(av).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, nil
	}
	return av, err
}
