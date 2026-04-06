package usecase

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type StoreCategoryUsecase interface {
	ListStoreCategories(ctx context.Context) ([]*model.StoreCategoryResponse, error)
	CreateStoreCategory(ctx context.Context, req *model.StoreCategoryCreateRequest) error
	UpdateStoreCategory(ctx context.Context, storeCategoryID int64, req *model.StoreCategoryUpdateRequest) error
	DeleteStoreCategory(ctx context.Context, storeCategoryID int64) error
}
