package usecase

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type AddressUsecase interface {
	CreateAddress(ctx context.Context, req *model.AddressCreateRequest) error
	UpdateAddress(ctx context.Context, req *model.AddressUpdateRequest) error
	FindAddressPagination(ctx context.Context, req *model.FindAddressPaginationRequest) (*model.FindAddressPaginationResponse, error)
	DeleteAddress(ctx context.Context, addressID int64) error
}
