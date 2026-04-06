package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type CartItemAttributeValueRepositoryImpl struct {
	db *gorm.DB
}

func NewCartItemAttributeValueRepositoryImpl(db *gorm.DB) repository.CartItemAttributeValueRepository {
	return &CartItemAttributeValueRepositoryImpl{db: db}
}

// FindCartItemAttributeByCartItemID implements repository.CartItemAttributeValueRepository.
func (c *CartItemAttributeValueRepositoryImpl) FindCartItemAttributeByCartItemID(ctx context.Context, profileID uuid.UUID, cartItemID int64) ([]*entity.CartItemAttributeValue, error) {
	db := database.GetDB(ctx, c.db)

	var attrs []*entity.CartItemAttributeValue

	err := db.WithContext(ctx).
		Joins("JOIN cart_items ON cart_items.cart_item_id = cart_item_attribute_values.cart_item_id").
		Where("cart_items.profile_id = ?", profileID).
		Where("cart_item_attribute_values.cart_item_id = ?", cartItemID).
		Preload("AttributeValue").
		Find(&attrs).Error

	if err != nil {
		return nil, err
	}

	return attrs, nil
}

// CreateCartItemAttributeValueFromCartItemID implements repository.CartItemAttributeValueRepository.
func (c *CartItemAttributeValueRepositoryImpl) CreateCartItemAttributeValue(ctx context.Context, attrValue *entity.CartItemAttributeValue) error {
	db := database.GetDB(ctx, c.db)
	attrValue.SetAuditFields(ctx)

	return db.WithContext(ctx).Create(attrValue).Error
}

// FindCartItemAttributeValueByCartItemID implements repository.CartItemAttributeValueRepository.
func (c *CartItemAttributeValueRepositoryImpl) FindCartItemAttributeValueByCartItemID(ctx context.Context, cartItemID int64) ([]*entity.CartItemAttributeValue, error) {
	db := database.GetDB(ctx, c.db)

	var attrs []*entity.CartItemAttributeValue

	err := db.WithContext(ctx).
		Preload("AttributeValue").
		Where("cart_item_id = ?", cartItemID).
		Find(&attrs).Error

	if err != nil {
		return nil, err
	}

	return attrs, nil
}

// DeleteCartItemAttributeValue implements repository.CartItemAttributeValueRepository.
func (c *CartItemAttributeValueRepositoryImpl) DeleteCartItemAttributeValue(ctx context.Context, cartItemAttributeValueID int64) error {
	db := database.GetDB(ctx, c.db)

	return db.WithContext(ctx).
		Where("cart_item_attribute_value_id = ?", cartItemAttributeValueID).
		Delete(&entity.CartItemAttributeValue{}).Error
}

// UpdateCartItemAttributeValue implements repository.CartItemAttributeValueRepository.
func (c *CartItemAttributeValueRepositoryImpl) UpdateCartItemAttributeValue(ctx context.Context, cartItemAttributeValue *entity.CartItemAttributeValue) error {
	db := database.GetDB(ctx, c.db)
	cartItemAttributeValue.SetUpdatedBy(ctx)

	result := db.WithContext(ctx).Model(cartItemAttributeValue).
		Where("cart_item_attribute_value_id = ? AND version = ?", cartItemAttributeValue.CartItemAttributeValueID, cartItemAttributeValue.Version).
		Save(cartItemAttributeValue)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}

	return nil
}
