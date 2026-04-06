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

type FavouriteStoreHandler struct {
	favouriteStoreUsecase usecase.FavouriteStoreUsecase
}

func NewFavouriteStoreHandler(favouriteStoreUsecase usecase.FavouriteStoreUsecase) *FavouriteStoreHandler {
	return &FavouriteStoreHandler{favouriteStoreUsecase: favouriteStoreUsecase}
}

// Q: is it neccessary to have update but it has only add/remove?
func (fv *FavouriteStoreHandler) CreateOwnFavouriteStore(c *fiber.Ctx) error {
	req := &model.FavouriteStoreCreateRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}
	if err := fv.favouriteStoreUsecase.CreateFavouriteStore(c.Context(), req.StoreID); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusCreated, constants.MsgFavouriteStoreCreatedSuccess, nil)
}

func (fv *FavouriteStoreHandler) FindOwnFavouriteStorePagination(c *fiber.Ctx) error {
	latStr := c.Query("lat")
	longStr := c.Query("long")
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

	req := &model.FindFavouriteStorePaginationRequest{
		Latitude:  &lat,
		Longitude: &long,
	}
	utils.InitUniversalOffsetPaginationFromQuery(c, &req.UniversalPaginationRequest)

	// Call usecase
	paginationResponse, err := fv.favouriteStoreUsecase.FindFavouriteStorePagination(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}

	// Return response with header, data, pagination structure
	return response.SuccessWithPagination(c, fiber.StatusOK, constants.OperationSuccess, paginationResponse.FavouriteStores, paginationResponse.Pagination)
}

func (fv *FavouriteStoreHandler) FindOwnFavouriteStoreList(c *fiber.Ctx) error {
	favouriteStores, err := fv.favouriteStoreUsecase.FindFavouriteStoreList(c.Context())
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, favouriteStores)
}

func (fv *FavouriteStoreHandler) DeleteMyFavoriteStore(c *fiber.Ctx) error {
	storeIDStr := c.Params("store_id")
	storeID, err := strconv.ParseInt(storeIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	if err := fv.favouriteStoreUsecase.DeleteFavoriteStore(c.Context(), storeID); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusNoContent, constants.MsgFavouriteStoreDeletedSuccess, nil)
}
