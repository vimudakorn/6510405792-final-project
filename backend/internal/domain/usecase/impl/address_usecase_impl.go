package usecase

import (
	"context"
	"log/slog"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type AddressUsecaseImpl struct {
	addressRepo repository.AddressRepository
}

func NewAddressUsecaseImpl(addressRepo repository.AddressRepository) usecase.AddressUsecase {
	return &AddressUsecaseImpl{addressRepo: addressRepo}
}

// CreateAddress implements usecase.AddressUsecase.
func (a *AddressUsecaseImpl) CreateAddress(ctx context.Context, req *model.AddressCreateRequest) error {

	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	address := &entity.Address{
		ProfileID:          profileID,
		ContactName:        req.ContactName,
		ContactPhoneNumber: req.ContactPhoneNumber,
		AddressName:        req.AddressName,
		AddressLine1:       req.AddressLine1,
		AddressLine2:       req.AddressLine2,
		SubDistrict:        req.SubDistrict,
		District:           req.District,
		Province:           req.Province,
		ZipCode:            req.ZipCode,
		Latitude:           req.Latitude,
		Longitude:          req.Longitude,
		Label:              req.Label,
		Note:               req.Note,
	}

	if err := a.addressRepo.Create(ctx, address); err != nil {
		slog.Error("Failed to create address: " + err.Error())
		return exceptions.NewInternalServerError(constants.MsgAddressCreatedFail)
	}
	return nil
}

// UpdateAddress implements usecase.AddressUsecase.
func (a *AddressUsecaseImpl) UpdateAddress(ctx context.Context, req *model.AddressUpdateRequest) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	// check this address is valid for this profileID
	oldAddress, err := a.addressRepo.FindAddressByAddressIDAndProfileID(ctx, req.AddressID, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgAddressCannotFound)
	}
	if oldAddress == nil {
		return exceptions.NewInternalServerError(constants.MsgAddressNotFound)
	}

	address := &entity.Address{
		AddressID:          req.AddressID,
		ProfileID:          profileID,
		ContactName:        req.ContactName,
		ContactPhoneNumber: req.ContactPhoneNumber,
		AddressName:        req.AddressName,
		AddressLine1:       req.AddressLine1,
		AddressLine2:       req.AddressLine2,
		SubDistrict:        req.SubDistrict,
		District:           req.District,
		Province:           req.Province,
		ZipCode:            req.ZipCode,
		Latitude:           req.Latitude,
		Longitude:          req.Longitude,
		Label:              req.Label,
		Note:               req.Note,
	}

	if err := a.addressRepo.Update(ctx, address); err != nil {
		slog.Error("Failed to update address: " + err.Error())
		return exceptions.NewInternalServerError(constants.MsgAddressUpdatedFail)
	}
	return nil
}

// FindAddressPagination implements usecase.AddressUsecase.
func (a *AddressUsecaseImpl) FindAddressPagination(ctx context.Context, req *model.FindAddressPaginationRequest) (*model.FindAddressPaginationResponse, error) {
	var addresses []*entity.Address
	var totalCount int64
	var err error

	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	// Execute pagination based on type
	if req.IsOffsetPagination() {
		addresses, totalCount, err = a.addressRepo.FindAddressesByProfileIDWithOffsetPagination(ctx, profileID, req.GetOffsetOptions())
	} else {
		return nil, exceptions.NewBadRequestError("Invalid pagination type")
	}

	if err != nil {
		slog.Error("Error finding addresses with pagination", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	// Convert entities to response models
	addressResponses := make([]model.AddressResponse, len(addresses))
	for i, address := range addresses {
		addressResponses[i] = model.AddressResponse{
			AddressID:          address.AddressID,
			ContactName:        address.ContactName,
			ContactPhoneNumber: address.ContactPhoneNumber,
			AddressName:        address.AddressName,
			AddressLine1:       address.AddressLine1,
			AddressLine2:       address.AddressLine2,
			SubDistrict:        address.SubDistrict,
			District:           address.District,
			Province:           address.Province,
			ZipCode:            address.ZipCode,
			Latitude:           address.Latitude,
			Longitude:          address.Longitude,
			Label:              address.Label,
			Note:               address.Note,
		}
	}

	// Create response with universal pagination
	response := &model.FindAddressPaginationResponse{
		Addresses: addressResponses,
	}

	if req.IsOffsetPagination() {
		// Create offset pagination metadata
		offsetPagination := offset_pagination.NewOffsetPaginationDto(
			int(totalCount),
			req.GetOffsetOptions(),
		)

		response.Pagination = offsetPagination
	}
	return response, nil
}

// DeleteAddress implements usecase.AddressUsecase.
func (a *AddressUsecaseImpl) DeleteAddress(ctx context.Context, addressID int64) error {
	// // Q: is it neccessary to check addressID existing before check is this contain in profile , or just check in profile is enough
	// // check addressID is exist?
	// // --- code ---
	// address, err := a.addressRepo.FindAddressByAddressID(ctx, addressID)
	// if err != nil {
	// 	return exceptions.NewInternalServerError(constants.MsgAddressCannotFound)
	// }
	// if address == nil {
	// 	return exceptions.NewNotFoundError(constants.MsgAddressNotFound)
	// }

	// check this profile has this addressID
	// --- code ---

	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return err
	}

	ownAddress, err := a.addressRepo.FindAddressByAddressIDAndProfileID(ctx, addressID, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgAddressCannotFound)
	}
	if ownAddress == nil {
		return exceptions.NewNotFoundError(constants.MsgAddressPermissionFailed)
	}

	// delete
	// --- code ---
	if err := a.addressRepo.Delete(ctx, ownAddress.AddressID); err != nil {
		return exceptions.NewInternalServerError(constants.MsgAddressDeletedFail)
	}
	return nil
}
