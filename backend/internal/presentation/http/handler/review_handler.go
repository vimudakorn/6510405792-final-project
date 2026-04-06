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

type ReviewHandler struct {
	reviewUsecase usecase.ReviewUsecase
}

func NewReviewHandler(reviewUsecase usecase.ReviewUsecase) *ReviewHandler {
	return &ReviewHandler{reviewUsecase: reviewUsecase}
}

func (r *ReviewHandler) CreateStoreReview(c *fiber.Ctx) error {
	orderIDStr := c.Params("order_id")
	orderID, err := strconv.ParseInt(orderIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	req := &model.CreateStoreReviewRequest{
		OrderID: orderID,
	}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	resp, err := r.reviewUsecase.CreateStoreReview(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusCreated, constants.MsgReviewCreatedSuccess, resp)
}

func (r *ReviewHandler) CreateRiderReview(c *fiber.Ctx) error {
	orderIDStr := c.Params("order_id")
	orderID, err := strconv.ParseInt(orderIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	req := &model.CreateRiderReviewRequest{
		OrderID: orderID,
	}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	resp, err := r.reviewUsecase.CreateRiderReview(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusCreated, constants.MsgReviewCreatedSuccess, resp)
}

func (r *ReviewHandler) FindStoreReviewPagination(c *fiber.Ctx) error {
	storeIDStr := c.Params("store_id")
	storeID, err := strconv.ParseInt(storeIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidStoreID)
	}
	req := &model.FindStoreReviewPaginationRequest{
		StoreID: storeID,
	}
	utils.InitUniversalOffsetPaginationFromQuery(c, &req.UniversalPaginationRequest)
	paginationResponse, err := r.reviewUsecase.FindStoreReviewPagination(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.SuccessWithPagination(c, fiber.StatusOK, constants.OperationSuccess, paginationResponse.StoreReviews, paginationResponse.Pagination)
}
