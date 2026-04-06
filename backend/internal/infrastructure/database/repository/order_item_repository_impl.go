package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type OrderItemRepositoryImpl struct {
	db *gorm.DB
}

func NewOrderItemRepositoryImpl(db *gorm.DB) repository.OrderItemRepository {
	return &OrderItemRepositoryImpl{db: db}
}

// AddOrderItemToOrder implements repository.OrderItemRepository.
func (o *OrderItemRepositoryImpl) AddOrderItemToOrder(ctx context.Context, orderItem *entity.OrderItem) error {
	db := database.GetDB(ctx, o.db)
	orderItem.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(orderItem).Error
}

func (o *OrderItemRepositoryImpl) ListActiveOrderItems(ctx context.Context) ([]*entity.OrderItem, error) {
	items := []*entity.OrderItem{}
	db := database.GetDB(ctx, o.db)
	if err := db.WithContext(ctx).
		Model(&entity.OrderItem{}).
		Where("order_items.active = ?", true).
		Find(&items).Error; err != nil {
		return nil, err
	}
	return items, nil
}

func (o *OrderItemRepositoryImpl) ListOrderItemsByOrderIDs(ctx context.Context, orderIDs []int64) ([]*entity.OrderItem, error) {
	items := []*entity.OrderItem{}
	if len(orderIDs) == 0 {
		return items, nil
	}

	db := database.GetDB(ctx, o.db)
	if err := db.WithContext(ctx).
		Model(&entity.OrderItem{}).
		Where("order_items.active = ?", true).
		Where("order_items.order_id IN ?", orderIDs).
		Find(&items).Error; err != nil {
		return nil, err
	}
	return items, nil
}
