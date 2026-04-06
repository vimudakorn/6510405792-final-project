package usecase

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type RiderUsecase interface {
	Create(ctx context.Context, req *model.CreateRiderRequest) error
	GetRiderInfo(ctx context.Context) (*model.RiderDetailResponse, error)
	UpdateRiderProfileImage(ctx context.Context, req *model.UpdateRiderProfileImageRequest) error
	DeleteRiderProfileImage(ctx context.Context) error
	AdminUpdateVerifyStatus(ctx context.Context, riderID int64, isVerify bool) error
	// ValidateCanSetRiderReady checks the riders table: profile must be a rider and not currently banned (same rules as job-offer candidate selection).
	ValidateCanSetRiderReady(ctx context.Context, profileID uuid.UUID) error
}
