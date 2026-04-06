package usecase

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type FoodCategoryUsecase interface {
	CreateFoodCategory(ctx context.Context, req *model.FoodCategoryCreateRequest) error
	UpdateFoodCategory(ctx context.Context, storeCategoryID int64, req *model.FoodCategoryUpdateRequest) error
	DeleteFoodCategory(ctx context.Context, storeCategoryID int64) error
}
