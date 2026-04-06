package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type FoodCategoryRepository interface {
	FindByFoodCategoryID(ctx context.Context, foodCategoryID int64) (*entity.FoodCategory, error)
	CreateFoodCategory(ctx context.Context, foodCategory *entity.FoodCategory) error
	UpdateFoodCategory(ctx context.Context, foodCategory *entity.FoodCategory) error
	HardDelete(ctx context.Context, foodCategoryID int64) error
}
