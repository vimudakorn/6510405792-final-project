package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type AttributeRepository interface {
	// CreateAttributeFromMenuID(ctx context.Context, attribute *entity.Attribute) (*entity.Attribute, error)
	// UpdateAttributeFromAttributeIDAndMenuID(ctx context.Context, attribute *entity.Attribute) (*entity.Attribute, error)
	// FindAttributeByAttributeID(ctx context.Context, attributeID int64) (*entity.Attribute, error)

	FindAttributesByMenuID(ctx context.Context, menuID int64) ([]*entity.Attribute, error)
	CreateAttribute(ctx context.Context, attr *entity.Attribute) (*entity.Attribute, error)
	UpdateAttribute(ctx context.Context, attr *entity.Attribute) (*entity.Attribute, error)
	DeleteAttributeByID(ctx context.Context, attributeID int64) error
	FindAttributeByIDAndMenuID(ctx context.Context, attributeID int64, menuID int64) (*entity.Attribute, error)
}
