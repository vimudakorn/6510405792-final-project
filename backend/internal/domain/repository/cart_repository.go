package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type CartRepository interface {
	FindCartByProfileID(ctx context.Context, profileID uuid.UUID) (*entity.Cart, error) // Deprecated: Use FindCartsByProfileID or FindCartByProfileIDAndStoreID
	FindCartsByProfileID(ctx context.Context, profileID uuid.UUID) ([]*entity.Cart, error)
	FindCartByProfileIDAndStoreID(ctx context.Context, profileID uuid.UUID, storeID int64) (*entity.Cart, error)
	FindCartByCartID(ctx context.Context, cartID int64) (*entity.Cart, error)
	Create(ctx context.Context, cart *entity.Cart) error
	UpdateCart(ctx context.Context, cart *entity.Cart) error
	DeleteCart(ctx context.Context, cartID int64) error
}
