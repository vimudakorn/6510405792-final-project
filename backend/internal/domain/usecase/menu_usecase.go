package usecase

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type MenuUsecase interface {
	CreateMenu(ctx context.Context, req *model.MenuCreateRequest) (*model.MenuDetailResponse, error)
	UpdateMenuImage(ctx context.Context, req *model.MenuImageUpdateRequest) error
	UpdateOwnMenuByMenuID(ctx context.Context, req *model.MenuUpdateRequest) error
	DeleteOwnMenuByMenuID(ctx context.Context, menuID int64) error
	FindAllByStoreID(ctx context.Context, storeID int64) ([]*model.TotalMenuResponse, error)
	FindOwnMenus(ctx context.Context) ([]*model.TotalMenuResponse, error)
	FindByMenuID(ctx context.Context, menuID int64) (*model.MenuDetailResponse, error)
	GetRecommendations(ctx context.Context, lat, long *float64) ([]*model.MenuDetailResponse, error)
}
