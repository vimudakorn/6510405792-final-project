package handler

import (
	"strconv"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type AddressHandler struct {
	addressUsecase usecase.AddressUsecase
}

func NewAddressHandler(addressUsecase usecase.AddressUsecase) *AddressHandler {
	return &AddressHandler{addressUsecase: addressUsecase}
}

func (a *AddressHandler) CreateAddress(c *fiber.Ctx) error {
	req := &model.AddressCreateRequest{}

	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := a.addressUsecase.CreateAddress(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}

	return response.SuccessWithoutMessage(c, fiber.StatusCreated, constants.MsgAddressCreatedSuccess)
}

func (a *AddressHandler) UpdateAddress(c *fiber.Ctx) error {
	// Q: get addressID from param instead
	addressID, err := strconv.Atoi(c.Params("address_id"))
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidAddressID)
	}
	req := &model.AddressUpdateRequest{}
	req.AddressID = int64(addressID)
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	// Q: or i should change to UpdateAddress(c.Context(), addressID, req) and remove addressID from req?
	if err := a.addressUsecase.UpdateAddress(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}

	return response.SuccessWithoutMessage(c, fiber.StatusOK, constants.MsgAddressUpdatedSuccess)
}

// Q: how to get own address info or get all address info
func (a *AddressHandler) FindAddressPagination(c *fiber.Ctx) error {
	req := &model.FindAddressPaginationRequest{}
	utils.InitUniversalOffsetPaginationFromQuery(c, &req.UniversalPaginationRequest)
	// Call usecase
	paginationResponse, err := a.addressUsecase.FindAddressPagination(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}

	// Return response with header, data, pagination structure
	return response.SuccessWithPagination(c, fiber.StatusOK, constants.OperationSuccess, paginationResponse.Addresses, paginationResponse.Pagination)
}

func (a *AddressHandler) DeleteOwnAddress(c *fiber.Ctx) error {
	addressIDStr := c.Params("address_id")
	addressID, err := strconv.ParseInt(addressIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	if err := a.addressUsecase.DeleteAddress(c.Context(), addressID); err != nil {
		return response.Error(c, fiber.StatusInternalServerError, constants.MsgAddressDeletedFail)
	}
	return response.SuccessWithoutMessage(c, fiber.StatusNoContent, constants.MsgAddressDeletedSuccess)
}
