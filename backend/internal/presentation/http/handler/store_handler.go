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

type StoreHandler struct {
	storeUsecase usecase.StoreUsecase
}

func NewStoreHandler(storeUsecase usecase.StoreUsecase) *StoreHandler {
	return &StoreHandler{storeUsecase: storeUsecase}
}

func (s *StoreHandler) OwnStoreDetail(c *fiber.Ctx) error {
	storeResponse, err := s.storeUsecase.OwnStoreDetail(c.Context())
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, storeResponse)
}

func (s *StoreHandler) GetStoreDetail(c *fiber.Ctx) error {
	storeIDStr := c.Params("store_id")
	storeID, err := strconv.ParseInt(storeIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidStoreID)
	}

	var lat, long *float64
	latStr := c.Query("latitude")
	longStr := c.Query("longitude")
	if latStr != "" && longStr != "" {
		latVal, err := strconv.ParseFloat(latStr, 64)
		if err != nil || latVal < -90 || latVal > 90 {
			return response.Error(c, fiber.StatusBadRequest, constants.MsgLatitudeLongitudeRequired)
		}
		longVal, err := strconv.ParseFloat(longStr, 64)
		if err != nil || longVal < -180 || longVal > 180 {
			return response.Error(c, fiber.StatusBadRequest, constants.MsgLatitudeLongitudeRequired)
		}
		lat = &latVal
		long = &longVal
	}

	storeResponse, err := s.storeUsecase.GetStoreDetail(c.Context(), storeID, lat, long)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, storeResponse)
}

func (s *StoreHandler) CreateOwnStore(c *fiber.Ctx) error {
	req := &model.StoreCreateRequest{}

	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := s.storeUsecase.CreateStore(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusCreated, constants.MsgStoreCreatedSuccess, nil)
}

func (s *StoreHandler) UpdateOwnStoreDetail(c *fiber.Ctx) error {
	req := &model.StoreUpdateRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := s.storeUsecase.UpdateStore(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusOK, constants.MsgUpdated, nil)
}

func (s *StoreHandler) UpdateOwnStoreImage(c *fiber.Ctx) error {

	formFileData, err := utils.ParseFormFile(c, "file")
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, err.Error())
	}

	updateReq := &model.UpdateStoreImageRequest{
		StoreImage: formFileData,
	}

	if err := middleware.ValidateAndBind(c, updateReq); err != nil {
		return response.HandleError(c, err)
	}

	if err := s.storeUsecase.UpdateStoreImage(c.Context(), updateReq); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgUpdated, nil)
}

func (s *StoreHandler) DeleteOwnStoreImage(c *fiber.Ctx) error {
	if err := s.storeUsecase.DeleteStoreImage(c.Context()); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgUpdated, nil)
}

func (s *StoreHandler) FindStorePagination(c *fiber.Ctx) error {
	// Latitude and longitude are required for listing stores (distance-based)
	latStr := c.Query("latitude")
	longStr := c.Query("longitude")
	if latStr == "" || longStr == "" {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgLatitudeLongitudeRequired)
	}
	lat, err := strconv.ParseFloat(latStr, 64)
	if err != nil || lat < -90 || lat > 90 {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgLatitudeLongitudeRequired)
	}
	long, err := strconv.ParseFloat(longStr, 64)
	if err != nil || long < -180 || long > 180 {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgLatitudeLongitudeRequired)
	}

	req := &model.FindStorePaginationRequest{
		Latitude:  &lat,
		Longitude: &long,
	}
	utils.InitUniversalOffsetPaginationFromQuery(c, &req.UniversalPaginationRequest)

	// Call usecase
	paginationResponse, err := s.storeUsecase.FindStorePagination(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}

	// Return response with header, data, pagination structure
	return response.SuccessWithPagination(c, fiber.StatusOK, constants.OperationSuccess, paginationResponse.Stores, paginationResponse.Pagination)
}

func (s *StoreHandler) AdminUpdateVerifyStatus(c *fiber.Ctx) error {
	storeID, err := strconv.Atoi(c.Params("store_id"))
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidStoreID)
	}

	isVerify, err := strconv.ParseBool(c.Query("is_verify"))
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidIsVerifyValue)
	}

	if err := s.storeUsecase.AdminUpdateVerifyStatus(c.Context(), int64(storeID), isVerify); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgIsVerifyUpdatedSuccess, nil)
}

func (s *StoreHandler) DeleteOwnStore(c *fiber.Ctx) error {
	if err := s.storeUsecase.DeleteOwnStore(c.Context()); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusNoContent, constants.MsgStoreDeletedSuccess, nil)
}

func (s *StoreHandler) AdminDeleteStore(c *fiber.Ctx) error {
	storeIDStr := c.Params("store_id")
	storeID, err := strconv.ParseInt(storeIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}
	if err := s.storeUsecase.AdminDeleteStore(c.Context(), storeID); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusNoContent, constants.MsgStoreDeletedSuccess, nil)
}

// GetRecommendations returns personalized store (restaurant) recommendations. Lat/long required; profile from context; K and radius from config/usecase.
func (s *StoreHandler) GetRecommendations(c *fiber.Ctx) error {
	req := &model.StoreRecommendationRequest{}
	if err := middleware.ValidateAndBindQuery(c, req); err != nil {
		return response.HandleError(c, err)
	}
	recommendations, err := s.storeUsecase.GetRecommendations(c.Context(), &req.Latitude, &req.Longitude)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, fiber.Map{
		"recommendations": recommendations,
	})
}
