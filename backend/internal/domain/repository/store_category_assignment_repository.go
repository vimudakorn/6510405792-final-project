package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type StoreCategoryAssignmentRepository interface {
	Create(ctx context.Context, storeCategoryAssign *entity.StoreCategoryAssignment) error
	HardDeleteAssignmentByStoreID(ctx context.Context, storeID int64) error
}
