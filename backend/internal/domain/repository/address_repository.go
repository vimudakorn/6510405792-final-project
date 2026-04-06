package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
)

type AddressRepository interface {
	Create(ctx context.Context, address *entity.Address) error
	Update(ctx context.Context, address *entity.Address) error
	FindAddressByAddressID(ctx context.Context, addressID int64) (*entity.Address, error)
	FindAddressByAddressIDAndProfileID(ctx context.Context, addressID int64, profileID uuid.UUID) (*entity.Address, error)
	FindAddressesByProfileID(ctx context.Context, profileID uuid.UUID) ([]*entity.Address, error)
	FindAddressesByProfileIDWithOffsetPagination(ctx context.Context, profileID uuid.UUID, options *offset_pagination.PageOptionsDto) ([]*entity.Address, int64, error)
	FindAddressesWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.Address, int64, error)
	Delete(ctx context.Context, addressID int64) error
}
