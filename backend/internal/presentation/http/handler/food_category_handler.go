package handler

import (
	"strconv"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

type FoodCategoryHandler struct {
	foodCategoryUsecase usecase.FoodCategoryUsecase
}

func NewFoodCategoryHandler(foodCategoryUsecase usecase.FoodCategoryUsecase) *FoodCategoryHandler {
	return &FoodCategoryHandler{
		foodCategoryUsecase: foodCategoryUsecase,
	}
}

func (fc *FoodCategoryHandler) CreateFoodCategory(c *fiber.Ctx) error {
	req := &model.FoodCategoryCreateRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := fc.foodCategoryUsecase.CreateFoodCategory(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(
		c,
		fiber.StatusCreated,
		constants.MsgFoodCategoryCreatedSuccess,
		nil,
	)
}

func (fc *FoodCategoryHandler) UpdateFoodCategory(c *fiber.Ctx) error {
	foodCategoryIDStr := c.Params("food_category_id")
	foodCategoryID, err := strconv.ParseInt(foodCategoryIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	req := &model.FoodCategoryUpdateRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := fc.foodCategoryUsecase.UpdateFoodCategory(
		c.Context(),
		foodCategoryID,
		req,
	); err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(
		c,
		fiber.StatusOK,
		constants.MsgFoodCategoryUpdatedSuccess,
		nil,
	)
}

func (fc *FoodCategoryHandler) DeleteFoodCategory(c *fiber.Ctx) error {
	foodCategoryIDStr := c.Params("food_category_id")
	foodCategoryID, err := strconv.ParseInt(foodCategoryIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	if err := fc.foodCategoryUsecase.DeleteFoodCategory(
		c.Context(),
		foodCategoryID,
	); err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(
		c,
		fiber.StatusNoContent,
		constants.MsgFoodCategoryDeletedSuccess,
		nil,
	)
}
