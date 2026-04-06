package handler

import (
	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type AdminDirectoryHandler struct {
	uc usecase.AdminDirectoryUsecase
}

func NewAdminDirectoryHandler(uc usecase.AdminDirectoryUsecase) *AdminDirectoryHandler {
	return &AdminDirectoryHandler{uc: uc}
}

func (h *AdminDirectoryHandler) offsetListRequest(c *fiber.Ctx) *model.FindAdminListPaginationRequest {
	req := &model.FindAdminListPaginationRequest{}
	utils.InitUniversalOffsetPaginationFromQuery(c, &req.UniversalPaginationRequest)
	return req
}

func (h *AdminDirectoryHandler) GetMyAdminInfo(c *fiber.Ctx) error {
	info, err := h.uc.GetMyAdminInfo(c.Context())
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, info)
}

func (h *AdminDirectoryHandler) UpdateMyAdminProfile(c *fiber.Ctx) error {
	req := &model.UpdateAdminProfileRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := h.uc.UpdateMyAdminProfile(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgUpdated, nil)
}

func (h *AdminDirectoryHandler) UpdateMyAdminProfileImage(c *fiber.Ctx) error {
	formFileData, err := utils.ParseFormFile(c, "file")
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, err.Error())
	}

	req := &model.UpdateAdminProfileImageRequest{
		ProfileImage: formFileData,
	}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := h.uc.UpdateMyAdminProfileImage(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgUpdated, nil)
}

func (h *AdminDirectoryHandler) DeleteMyAdminProfileImage(c *fiber.Ctx) error {
	if err := h.uc.DeleteMyAdminProfileImage(c.Context()); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgUpdated, nil)
}

func (h *AdminDirectoryHandler) ListUsers(c *fiber.Ctx) error {
	req := h.offsetListRequest(c)
	res, err := h.uc.ListUsers(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.SuccessWithPagination(c, fiber.StatusOK, constants.OperationSuccess, res.Users, res.Pagination)
}

func (h *AdminDirectoryHandler) ListStores(c *fiber.Ctx) error {
	req := h.offsetListRequest(c)
	res, err := h.uc.ListStores(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.SuccessWithPagination(c, fiber.StatusOK, constants.OperationSuccess, res.Stores, res.Pagination)
}

func (h *AdminDirectoryHandler) ListRiders(c *fiber.Ctx) error {
	req := h.offsetListRequest(c)
	res, err := h.uc.ListRiders(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.SuccessWithPagination(c, fiber.StatusOK, constants.OperationSuccess, res.Riders, res.Pagination)
}

func (h *AdminDirectoryHandler) ListAdmins(c *fiber.Ctx) error {
	req := h.offsetListRequest(c)
	res, err := h.uc.ListAdmins(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.SuccessWithPagination(c, fiber.StatusOK, constants.OperationSuccess, res.Admins, res.Pagination)
}
