package usecase

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type ProfileUsecase interface {
	GetProfileInfo(ctx context.Context) (*model.ProfileInfoResponse, error)
	UpdateProfile(ctx context.Context, req *model.UpdateProfileRequest) error
	UpdateProfileImage(ctx context.Context, req *model.UpdateProfileImageRequest) error
	DeleteProfileImage(ctx context.Context) error
}
