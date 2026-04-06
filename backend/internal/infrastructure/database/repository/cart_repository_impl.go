package repository

import (
	"context"
	"errors"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type CartRepositoryImpl struct {
	db *gorm.DB
}

func NewCartRepositoryImpl(db *gorm.DB) repository.CartRepository {
	return &CartRepositoryImpl{db: db}
}

// FindCartByProfileID implements repository.CartRepository.
// Deprecated: Use FindCartsByProfileID or FindCartByProfileIDAndStoreID instead
func (c *CartRepositoryImpl) FindCartByProfileID(ctx context.Context, profileID uuid.UUID) (*entity.Cart, error) {
	cart := &entity.Cart{}
	db := database.GetDB(ctx, c.db)
	err := db.WithContext(ctx).
		Preload("Items").
		Preload("Items.Menu").
		Preload("Items.CartItemAttributeValues").
		Preload("Items.CartItemAttributeValues.AttributeValue").
		Preload("Store").
		Where("profile_id = ?", profileID).
		First(cart).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return cart, nil
}

// FindCartsByProfileID implements repository.CartRepository.
func (c *CartRepositoryImpl) FindCartsByProfileID(ctx context.Context, profileID uuid.UUID) ([]*entity.Cart, error) {
	var carts []*entity.Cart
	db := database.GetDB(ctx, c.db)
	err := db.WithContext(ctx).
		Preload("Items").
		Preload("Items.Menu").
		Preload("Items.CartItemAttributeValues").
		Preload("Items.CartItemAttributeValues.AttributeValue").
		Preload("Store").
		Preload("Store.OpenTime").
		Where("profile_id = ?", profileID).
		Find(&carts).Error
	if err != nil {
		return nil, err
	}
	return carts, nil
}

// FindCartByProfileIDAndStoreID implements repository.CartRepository.
func (c *CartRepositoryImpl) FindCartByProfileIDAndStoreID(ctx context.Context, profileID uuid.UUID, storeID int64) (*entity.Cart, error) {
	cart := &entity.Cart{}
	db := database.GetDB(ctx, c.db)
	err := db.WithContext(ctx).
		Preload("Items").
		Preload("Items.Menu").
		Preload("Items.CartItemAttributeValues").
		Preload("Items.CartItemAttributeValues.AttributeValue").
		Preload("Store").
		Where("profile_id = ? AND store_id = ?", profileID, storeID).
		First(cart).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return cart, nil
}

// FindCartByCartID implements repository.CartRepository.
func (c *CartRepositoryImpl) FindCartByCartID(ctx context.Context, cartID int64) (*entity.Cart, error) {
	cart := &entity.Cart{}
	db := database.GetDB(ctx, c.db)
	err := db.WithContext(ctx).
		Preload("Items").
		Preload("Items.Menu").
		Preload("Items.CartItemAttributeValues").
		Preload("Items.CartItemAttributeValues.AttributeValue").
		Preload("Store").
		Preload("Store.OpenTime").
		Where("cart_id = ?", cartID).
		First(cart).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return cart, nil
}

// Create implements repository.CartRepository.
func (c *CartRepositoryImpl) Create(ctx context.Context, cart *entity.Cart) error {
	db := database.GetDB(ctx, c.db)
	cart.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(cart).Error
}

// UpdateCart implements repository.CartRepository.
func (c *CartRepositoryImpl) UpdateCart(ctx context.Context, cart *entity.Cart) error {
	db := database.GetDB(ctx, c.db)
	cart.SetUpdatedBy(ctx)

	// Temporarily store Items to prevent GORM from trying to save nested associations
	// This prevents "ON CONFLICT DO UPDATE command cannot affect row a second time" error
	// when cart has Items loaded (GORM's Save() tries to save all nested associations in batch)
	items := cart.Items
	cart.Items = nil

	// Save cart without Items - this will trigger BeforeUpdate hook for version increment
	err := db.WithContext(ctx).Save(cart).Error

	// Restore Items (not saved, just for reference)
	cart.Items = items

	return err
}

// DeleteCart implements repository.CartRepository.
func (c *CartRepositoryImpl) DeleteCart(ctx context.Context, cartID int64) error {
	db := database.GetDB(ctx, c.db)
	result := db.WithContext(ctx).
		Where("cart_id = ?", cartID).
		Delete(&entity.Cart{})
	if result.Error != nil {
		return result.Error
	}
	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound
	}
	return nil
}
