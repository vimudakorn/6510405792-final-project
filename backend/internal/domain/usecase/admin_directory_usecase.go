package usecase

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type AdminDirectoryUsecase interface {
	GetMyAdminInfo(ctx context.Context) (*model.AdminDirectoryAdminRow, error)
	UpdateMyAdminProfile(ctx context.Context, req *model.UpdateAdminProfileRequest) error
	UpdateMyAdminProfileImage(ctx context.Context, req *model.UpdateAdminProfileImageRequest) error
	DeleteMyAdminProfileImage(ctx context.Context) error
	ListUsers(ctx context.Context, req *model.FindAdminListPaginationRequest) (*model.AdminUserListResponse, error)
	ListStores(ctx context.Context, req *model.FindAdminListPaginationRequest) (*model.AdminStoreListResponse, error)
	ListRiders(ctx context.Context, req *model.FindAdminListPaginationRequest) (*model.AdminRiderListResponse, error)
	ListAdmins(ctx context.Context, req *model.FindAdminListPaginationRequest) (*model.AdminAdminListResponse, error)
}
