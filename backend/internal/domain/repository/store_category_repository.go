package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type StoreCategoryRepository interface {
	FindByStoreCategoryID(ctx context.Context, categoryID int64) (*entity.StoreCategory, error)
	FindAll(ctx context.Context) ([]*entity.StoreCategory, error)
	CreateStoreCategory(ctx context.Context, storeCategory *entity.StoreCategory) error
	UpdateStoreCategory(ctx context.Context, storeCategory *entity.StoreCategory) error
	HardDelete(ctx context.Context, storeCategoryID int64) error
}
