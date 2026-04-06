package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type CartItemRepositoryImpl struct {
	db *gorm.DB
}

func NewCartItemRepositoryImpl(db *gorm.DB) repository.CartItemRepository {
	return &CartItemRepositoryImpl{db: db}
}

// FindCartItemByCartID implements repository.CartItemRepository.
func (c *CartItemRepositoryImpl) FindCartItemByCartID(ctx context.Context, cartID int64) ([]*entity.CartItem, error) {
	db := database.GetDB(ctx, c.db)

	var items []*entity.CartItem

	err := db.WithContext(ctx).
		Preload("Menu").
		Preload("CartItemAttributeValues").
		Preload("CartItemAttributeValues.AttributeValue").
		Where("cart_id = ?", cartID).
		Find(&items).Error

	if err != nil {
		return nil, err
	}

	return items, nil
}

// FindCartItemsByMenuID implements repository.CartItemRepository.
func (c *CartItemRepositoryImpl) FindCartItemsByMenuID(ctx context.Context, menuID int64) ([]*entity.CartItem, error) {
	db := database.GetDB(ctx, c.db)
	var items []*entity.CartItem
	err := db.WithContext(ctx).
		Where("menu_id = ?", menuID).
		Find(&items).Error
	if err != nil {
		return nil, err
	}
	return items, nil
}

// CreateCartItem implements repository.CartItemRepository.
func (c *CartItemRepositoryImpl) CreateCartItem(ctx context.Context, cartItem *entity.CartItem) error {
	db := database.GetDB(ctx, c.db)
	cartItem.SetAuditFields(ctx)

	return db.WithContext(ctx).
		Create(cartItem).Error
}

// FindCartItemByID implements repository.CartItemRepository.
func (c *CartItemRepositoryImpl) FindCartItemByID(ctx context.Context, cartItemID int64) (*entity.CartItem, error) {
	db := database.GetDB(ctx, c.db)

	var item entity.CartItem

	err := db.WithContext(ctx).
		Preload("Menu").
		Preload("CartItemAttributeValues").
		Preload("CartItemAttributeValues.AttributeValue").
		Where("cart_item_id = ?", cartItemID).
		First(&item).Error

	if err == gorm.ErrRecordNotFound {
		return nil, nil
	}

	return &item, err
}

// UpdateCartItem implements repository.CartItemRepository.
func (c *CartItemRepositoryImpl) UpdateCartItem(ctx context.Context, cartItem *entity.CartItem) error {
	db := database.GetDB(ctx, c.db)
	cartItem.SetUpdatedBy(ctx)

	result := db.WithContext(ctx).Model(cartItem).
		Where("cart_item_id = ? AND version = ?", cartItem.CartItemID, cartItem.Version).
		Save(cartItem)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}

	return nil
}

// DeleteCartItem implements repository.CartItemRepository.
func (c *CartItemRepositoryImpl) DeleteCartItem(ctx context.Context, cartItemID int64) error {
	db := database.GetDB(ctx, c.db)

	result := db.WithContext(ctx).
		Where("cart_item_id = ?", cartItemID).
		Delete(&entity.CartItem{})

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound
	}

	return nil
}
