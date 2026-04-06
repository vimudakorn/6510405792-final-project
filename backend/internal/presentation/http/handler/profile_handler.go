package handler

import (
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
)

type ProfileHandler struct {
	profileUsecase usecase.ProfileUsecase
}

func NewProfileHandler(profileUsecase usecase.ProfileUsecase) *ProfileHandler {
	return &ProfileHandler{
		profileUsecase: profileUsecase,
	}
}

func (h *ProfileHandler) GetProfileInfo(c *fiber.Ctx) error {
	profile, err := h.profileUsecase.GetProfileInfo(c.Context())
	if err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, profile)
}

func (h *ProfileHandler) UpdateOwnProfile(c *fiber.Ctx) error {
	req := &model.UpdateProfileRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := h.profileUsecase.UpdateProfile(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgUpdated, nil)
}

func (h *ProfileHandler) UpdateOwnProfileImage(c *fiber.Ctx) error {
	formFileData, err := utils.ParseFormFile(c, "file")
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, err.Error())
	}

	req := &model.UpdateProfileImageRequest{
		ProfileImage: formFileData,
	}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := h.profileUsecase.UpdateProfileImage(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgUpdated, nil)
}

func (h *ProfileHandler) DeleteOwnProfileImage(c *fiber.Ctx) error {
	if err := h.profileUsecase.DeleteProfileImage(c.Context()); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgUpdated, nil)
}
