package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type AttributeValueRepository interface {
	// CreateAttributeValueFromMenuID(ctx context.Context, attributeValue *entity.AttributeValue) error
	// UpdateAttributeValueFromAttributeValueIDAndAttributeID(ctx context.Context, attributeValue *entity.AttributeValue) error
	// FindAttributeValueFromAttributeValueID(ctx context.Context, attributeValueID int64) (*entity.AttributeValue, error)

	FindAttributeValuesByAttributeID(ctx context.Context, attributeID int64) ([]*entity.AttributeValue, error)
	CreateAttributeValue(ctx context.Context, attribureValue *entity.AttributeValue) (*entity.AttributeValue, error)
	UpdateAttributeValue(ctx context.Context, attribureValue *entity.AttributeValue) (*entity.AttributeValue, error)
	DeleteAttributeValueByID(ctx context.Context, attributeValueID int64) error
	FindAttributeValueByIDAndAttributeID(ctx context.Context, attributeValueID int64, attributeID int64) (*entity.AttributeValue, error)
	FindAttributeValueByID(ctx context.Context, attributeValueID int64) (*entity.AttributeValue, error)
}
