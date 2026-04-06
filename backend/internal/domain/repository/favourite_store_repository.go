package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
)

type FavouriteStoreRepository interface {
	CreateOwnFavouriteStore(ctx context.Context, favStore *entity.FavouriteStore) error
	FindFavouriteStoresWithOffsetPagination(ctx context.Context, profileID uuid.UUID, options *offset_pagination.PageOptionsDto) ([]*entity.FavouriteStore, int64, error)
	FindFavouriteStoresMinimalByProfileID(ctx context.Context, profileID uuid.UUID) ([]model.FavouriteStoreListItem, error)
	FindFavouriteByProfileIDAndStoreID(ctx context.Context, profileID uuid.UUID, storeID int64) (*entity.FavouriteStore, error)
	Delete(ctx context.Context, favoriteStoreID int64) error
}
