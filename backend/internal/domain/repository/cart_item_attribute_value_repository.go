package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type CartItemAttributeValueRepository interface {
	FindCartItemAttributeValueByCartItemID(ctx context.Context, cartItemID int64) ([]*entity.CartItemAttributeValue, error)
	CreateCartItemAttributeValue(ctx context.Context, attrValue *entity.CartItemAttributeValue) error
	DeleteCartItemAttributeValue(ctx context.Context, cartItemAttributeValueID int64) error
	UpdateCartItemAttributeValue(ctx context.Context, cartItemAttributeValue *entity.CartItemAttributeValue) error
}
