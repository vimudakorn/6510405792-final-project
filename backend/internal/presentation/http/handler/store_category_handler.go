package handler

import (
	"strconv"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	base "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

type StoreCategoryHandler struct {
	storeCategoryUsecase usecase.StoreCategoryUsecase
}

func NewStoreCategoryHandler(storeCategoryUsecase usecase.StoreCategoryUsecase) *StoreCategoryHandler {
	return &StoreCategoryHandler{storeCategoryUsecase: storeCategoryUsecase}
}

func (sc *StoreCategoryHandler) ListStoreCategories(c *fiber.Ctx) error {
	categories, err := sc.storeCategoryUsecase.ListStoreCategories(c.Context())
	if err != nil {
		return response.HandleError(c, err)
	}
	resp := base.NewDataResponseBase[model.StoreCategoryResponse](categories, fiber.StatusOK, constants.OperationSuccess)
	return c.Status(fiber.StatusOK).JSON(resp)
}

func (sc *StoreCategoryHandler) CreateStoreCategory(c *fiber.Ctx) error {
	req := &model.StoreCategoryCreateRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := sc.storeCategoryUsecase.CreateStoreCategory(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusCreated, constants.MsgStoreCategoryCreatedSuccess, nil)
}

func (sc *StoreCategoryHandler) UpdateStoreCategory(c *fiber.Ctx) error {
	storeCategoryIDStr := c.Params("store_category_id")
	storeCategoryID, err := strconv.ParseInt(storeCategoryIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	req := &model.StoreCategoryUpdateRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := sc.storeCategoryUsecase.UpdateStoreCategory(c.Context(), storeCategoryID, req); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgStoreCategoryUpdatedSuccess, nil)
}

func (sc *StoreCategoryHandler) DeleteStoreCategory(c *fiber.Ctx) error {
	storeCategoryIDStr := c.Params("store_category_id")
	storeCategoryID, err := strconv.ParseInt(storeCategoryIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	if err := sc.storeCategoryUsecase.DeleteStoreCategory(c.Context(), storeCategoryID); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusNoContent, constants.MsgStoreCategoryDeletedSuccess, nil)
}
