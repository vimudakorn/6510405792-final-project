package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type OrderItemRepository interface {
	AddOrderItemToOrder(ctx context.Context, orderItem *entity.OrderItem) error
	// Export/reporting
	ListActiveOrderItems(ctx context.Context) ([]*entity.OrderItem, error)
	ListOrderItemsByOrderIDs(ctx context.Context, orderIDs []int64) ([]*entity.OrderItem, error)
}
