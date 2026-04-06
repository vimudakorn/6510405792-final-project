package usecase

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type CartUsecase interface {
	CreateOwnCart(ctx context.Context) error // Deprecated: Cart is created automatically when adding items
	AddCartItem(ctx context.Context, req *model.CartItemCreateRequest) error
	UpdateCartItemFromCartItemID(ctx context.Context, req *model.CartItemUpsertRequest) error
	FindCartsByProfileID(ctx context.Context) ([]*model.CartResponse, error)
	UpdateCart(ctx context.Context, cartID int64, req *model.CartUpdateRequest) error
	DeleteCart(ctx context.Context, cartID int64) error
	FindCartByID(ctx context.Context, cartID int64) (*model.CartResponse, error)
	UpdateCartItem(ctx context.Context, cartItemID int64, req *model.CartItemUpdateRequest) error
	DeleteCartItem(ctx context.Context, cartItemID int64) error
}
