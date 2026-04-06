package usecase

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type FavouriteStoreUsecase interface {
	CreateFavouriteStore(ctx context.Context, storeID int64) error
	FindFavouriteStorePagination(ctx context.Context, req *model.FindFavouriteStorePaginationRequest) (*model.FindFavouriteStorePaginationResponse, error)
	FindFavouriteStoreList(ctx context.Context) ([]model.FavouriteStoreListItem, error)
	DeleteFavoriteStore(ctx context.Context, storeID int64) error
}
