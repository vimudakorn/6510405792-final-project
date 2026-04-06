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

type FavouriteStoreUsecaseImpl struct {
	favouriteStoreRepo repository.FavouriteStoreRepository
	storeRepo          repository.StoreRepository
}

func NewFavouriteStoreUsecaseImpl(favouriteStoreRepo repository.FavouriteStoreRepository, storeRepo repository.StoreRepository) usecase.FavouriteStoreUsecase {
	return &FavouriteStoreUsecaseImpl{favouriteStoreRepo: favouriteStoreRepo, storeRepo: storeRepo}
}

// CreateFavouriteStore implements usecase.FavouriteStoreUsecase.
func (f *FavouriteStoreUsecaseImpl) CreateFavouriteStore(ctx context.Context, storeID int64) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return err
	}

	// // check is this storeID exist
	// store, err := f.storeRepo.FindStoreByStoreID(ctx, storeID)
	// if err != nil {
	// 	return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
	// }
	// if store == nil {
	// 	return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	// }

	existingFav, err := f.favouriteStoreRepo.FindFavouriteByProfileIDAndStoreID(ctx, profileID, storeID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgFavouriteStoreCannotFound)
	}
	if existingFav != nil {
		// already favourite → return 409 Conflict or 200 (depends on design)
		return exceptions.NewConflictError(constants.MsgFavouriteAlreadyExists)
	}

	favStore := &entity.FavouriteStore{
		ProfileID: profileID,
		StoreID:   storeID,
	}
	if err := f.favouriteStoreRepo.CreateOwnFavouriteStore(ctx, favStore); err != nil {
		return exceptions.NewInternalServerError(constants.MsgFavouriteStoreCreatedFail)
	}
	return nil
}

// FindFavouriteStorePagination implements usecase.FavouriteStoreUsecase.
func (f *FavouriteStoreUsecaseImpl) FindFavouriteStorePagination(ctx context.Context, req *model.FindFavouriteStorePaginationRequest) (*model.FindFavouriteStorePaginationResponse, error) {
	var favouriteStores []*entity.FavouriteStore
	var totalCount int64
	var err error
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	// Execute pagination based on type
	if req.IsOffsetPagination() {
		favouriteStores, totalCount, err = f.favouriteStoreRepo.FindFavouriteStoresWithOffsetPagination(ctx, profileID, req.GetOffsetOptions())
	} else {
		return nil, exceptions.NewBadRequestError("Invalid pagination type")
	}

	if err != nil {
		slog.Error("Error finding favouriteStores with pagination", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	// Convert entities to response models
	favouriteStoreResponses := make([]model.FavouriteStoreResponse, len(favouriteStores))
	for i, favouriteStore := range favouriteStores {
		openTimeResponses := make([]model.OpenTimeResponse, len(favouriteStore.Store.OpenTime))
		for i, opentime := range favouriteStore.Store.OpenTime {
			openTimeResponses[i] = model.OpenTimeResponse{
				DayOfWeek: opentime.DayOfWeek,
				OpenTime:  opentime.Open,
				CloseTime: opentime.Close,
			}
		}
		storeCategoryResponses := make([]model.StoreCategoriesResponse, len(favouriteStore.Store.StoreCategoryAssignment))
		for i, storeCategoryAssign := range favouriteStore.Store.StoreCategoryAssignment {
			storeCategoryResponses[i] = model.StoreCategoriesResponse{
				StoreCategoryID:   storeCategoryAssign.StoreCategoryID,
				StoreCategoryName: storeCategoryAssign.StoreCategory.CategoryName,
				StoreCategoryDesc: storeCategoryAssign.StoreCategory.CategoryDesc,
			}
		}

		rating := 0.0
		if favouriteStore.Store.Rating != nil {
			rating = *favouriteStore.Store.Rating
		}

		favouriteStoreResponses[i] = model.FavouriteStoreResponse{
			StoreID:         favouriteStore.StoreID,
			StoreName:       favouriteStore.Store.StoreName,
			StoreType:       favouriteStore.Store.StoreType,
			StoreStatus:     favouriteStore.Store.StoreStatus,
			StoreImagePath:  favouriteStore.Store.StoreImagePath,
			Address:         favouriteStore.Store.Address,
			Latitude:        favouriteStore.Store.Latitude,
			Longitude:       favouriteStore.Store.Longitude,
			PhoneNumber:     favouriteStore.Store.PhoneNumber,
			OpenTimes:       openTimeResponses,
			StoreCategories: storeCategoryResponses,
			Rating:          rating,
			ReviewCount:     favouriteStore.Store.ReviewCount,
			BehaviorScore:   favouriteStore.Store.BehaviorScore,
			IsVerify:        favouriteStore.Store.IsVerify,
		}
		if req.Latitude != nil && req.Longitude != nil {
			distance := utils.CalculateDistance(*req.Latitude, *req.Longitude, favouriteStore.Store.Latitude, favouriteStore.Store.Longitude)
			favouriteStoreResponses[i].Distance = &distance
			deliveryPrice := utils.CalculateDeliveryPrice(distance)
			favouriteStoreResponses[i].DeliveryPrice = &deliveryPrice
		}
	}

	// Create response with universal pagination
	response := &model.FindFavouriteStorePaginationResponse{
		FavouriteStores: favouriteStoreResponses,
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

func (f *FavouriteStoreUsecaseImpl) FindFavouriteStoreList(ctx context.Context) ([]model.FavouriteStoreListItem, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	favouriteStores, err := f.favouriteStoreRepo.FindFavouriteStoresMinimalByProfileID(ctx, profileID)
	if err != nil {
		slog.Error("Error finding favourite store list", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	return favouriteStores, nil
}

// DeleteFavoriteStore implements usecase.FavouriteStoreUsecase.
func (f *FavouriteStoreUsecaseImpl) DeleteFavoriteStore(ctx context.Context, storeID int64) error {
	// // Q: is it neccessary to check exist before check is contain in fav store list
	// // check is this store exist
	// store, err := f.storeRepo.FindStoreByStoreID(ctx, storeID)
	// if err != nil {
	// 	return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
	// }
	// if store == nil {
	// 	return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	// }

	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return err
	}

	// check is this store contained in favStore list
	favStore, err := f.favouriteStoreRepo.FindFavouriteByProfileIDAndStoreID(ctx, profileID, storeID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgFavouriteStoreCannotFound)
	}
	if favStore == nil {
		return exceptions.NewNotFoundError(constants.MsgFavouriteStoreCannotFound)
	}

	if err := f.favouriteStoreRepo.Delete(ctx, favStore.FavouriteStoreID); err != nil {
		return exceptions.NewInternalServerError(constants.MsgFavouriteStoreDeletedFail)
	}
	return nil
}
