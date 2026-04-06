package usecase

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type StoreUsecase interface {
	OwnStoreDetail(ctx context.Context) (*model.StoreResponse, error)
	GetStoreDetail(ctx context.Context, storeID int64, lat, long *float64) (*model.StoreResponse, error)
	CreateStore(ctx context.Context, req *model.StoreCreateRequest) error
	UpdateStore(ctx context.Context, req *model.StoreUpdateRequest) error
	UpdateStoreImage(ctx context.Context, req *model.UpdateStoreImageRequest) error
	DeleteStoreImage(ctx context.Context) error
	FindStorePagination(ctx context.Context, req *model.FindStorePaginationRequest) (*model.FindStorePaginationResponse, error)
	AdminUpdateVerifyStatus(ctx context.Context, storeID int64, isVerify bool) error
	DeleteOwnStore(ctx context.Context) error
	AdminDeleteStore(ctx context.Context, storeID int64) error
	GetRecommendations(ctx context.Context, lat, long *float64) ([]*model.StoreResponse, error)
}
