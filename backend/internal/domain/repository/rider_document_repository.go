package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type RiderDocumentRepository interface {
	Create(ctx context.Context, doc *entity.RiderDocument) error
	ListByRiderID(ctx context.Context, riderID int64) ([]*entity.RiderDocument, error)
}
