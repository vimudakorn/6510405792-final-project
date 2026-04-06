package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type CartItemRepository interface {
	FindCartItemByCartID(ctx context.Context, cartID int64) ([]*entity.CartItem, error)
	FindCartItemsByMenuID(ctx context.Context, menuID int64) ([]*entity.CartItem, error)
	CreateCartItem(ctx context.Context, cartItem *entity.CartItem) error
	FindCartItemByID(ctx context.Context, cartItemID int64) (*entity.CartItem, error)
	UpdateCartItem(ctx context.Context, cartItem *entity.CartItem) error
	DeleteCartItem(ctx context.Context, cartItemID int64) error
}
