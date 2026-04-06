package usecase

import (
	"context"
	"log/slog"
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type StoreUsecaseImpl struct {
	storeRepo               repository.StoreRepository
	profileRepo             repository.ProfileRepository
	storeCategoryRepo       repository.StoreCategoryRepository
	storeCategoryAssignRepo repository.StoreCategoryAssignmentRepository
	openTimeRepo            repository.OpenTimeRepository
	storeReviewRepo         repository.StoreReviewRepository
	txManager               service.TransactionService
	minioClient             service.MinIOClientService
	recommendation          service.RecommendationClientService
	notificationUC          usecase.NotificationUsecase
	adminRepo               repository.AdminRepository
}

func NewStoreUsecaseImpl(storeRepo repository.StoreRepository, profileRepo repository.ProfileRepository, storeCategoryRepo repository.StoreCategoryRepository, storeCategoryAssignRepo repository.StoreCategoryAssignmentRepository, openTimeRepo repository.OpenTimeRepository, storeReviewRepo repository.StoreReviewRepository, txManager service.TransactionService, minioClient service.MinIOClientService, recommendation service.RecommendationClientService, notificationUC usecase.NotificationUsecase, adminRepo repository.AdminRepository) usecase.StoreUsecase {
	return StoreUsecaseImpl{
		storeRepo:               storeRepo,
		profileRepo:             profileRepo,
		storeCategoryRepo:       storeCategoryRepo,
		storeCategoryAssignRepo: storeCategoryAssignRepo,
		openTimeRepo:            openTimeRepo,
		storeReviewRepo:         storeReviewRepo,
		txManager:               txManager,
		minioClient:             minioClient,
		recommendation:          recommendation,
		notificationUC:          notificationUC,
		adminRepo:               adminRepo,
	}
}

// OwnStoreDetail implements usecase.StoreUsecase.
func (s StoreUsecaseImpl) OwnStoreDetail(ctx context.Context) (*model.StoreResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	store, err := s.storeRepo.FindStoreByProfileID(ctx, profileID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
	}
	if store == nil {
		return nil, exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	}

	openTimeResponses := make([]model.OpenTimeResponse, len(store.OpenTime))
	for i, opentime := range store.OpenTime {
		openTimeResponses[i] = model.OpenTimeResponse{
			DayOfWeek: opentime.DayOfWeek,
			OpenTime:  opentime.Open,
			CloseTime: opentime.Close,
		}
	}
	storeCategoryResponses := make([]model.StoreCategoriesResponse, len(store.StoreCategoryAssignment))
	for i, storeCategoryAssign := range store.StoreCategoryAssignment {
		storeCategoryResponses[i] = model.StoreCategoriesResponse{
			StoreCategoryID:   storeCategoryAssign.StoreCategoryID,
			StoreCategoryName: storeCategoryAssign.StoreCategory.CategoryName,
			StoreCategoryDesc: storeCategoryAssign.StoreCategory.CategoryDesc,
		}
	}

	rating := 0.0
	if store.Rating != nil {
		rating = *store.Rating
	}

	return &model.StoreResponse{
		StoreID:         store.StoreID,
		StoreName:       store.StoreName,
		StoreType:       store.StoreType,
		StoreStatus:     store.StoreStatus,
		StoreImagePath:  store.StoreImagePath,
		Address:         store.Address,
		Latitude:        store.Latitude,
		Longitude:       store.Longitude,
		PhoneNumber:     store.PhoneNumber,
		OpenTimes:       openTimeResponses,
		StoreCategories: storeCategoryResponses,
		Rating:          rating,
		ReviewCount:     store.ReviewCount,
		BehaviorScore:   store.BehaviorScore,
		IsVerify:        store.IsVerify,
	}, nil
}

// GetStoreDetail implements usecase.StoreUsecase. Returns store by store_id (active, verified, not deleted only).
// When lat and long are provided, response includes distance (km) and delivery_price (THB).
func (s StoreUsecaseImpl) GetStoreDetail(ctx context.Context, storeID int64, lat, long *float64) (*model.StoreResponse, error) {
	store, err := s.storeRepo.FindStoreByStoreID(ctx, storeID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
	}
	if store == nil {
		return nil, exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	}
	if !store.Active {
		return nil, exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	}
	if store.DeletedAt.Valid {
		return nil, exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	}
	if !store.IsVerify {
		return nil, exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	}

	openTimeResponses := make([]model.OpenTimeResponse, len(store.OpenTime))
	for i, opentime := range store.OpenTime {
		openTimeResponses[i] = model.OpenTimeResponse{
			DayOfWeek: opentime.DayOfWeek,
			OpenTime:  opentime.Open,
			CloseTime: opentime.Close,
		}
	}
	storeCategoryResponses := make([]model.StoreCategoriesResponse, len(store.StoreCategoryAssignment))
	for i, storeCategoryAssign := range store.StoreCategoryAssignment {
		storeCategoryResponses[i] = model.StoreCategoriesResponse{
			StoreCategoryID:   storeCategoryAssign.StoreCategoryID,
			StoreCategoryName: storeCategoryAssign.StoreCategory.CategoryName,
			StoreCategoryDesc: storeCategoryAssign.StoreCategory.CategoryDesc,
		}
	}

	rating := 0.0
	if store.Rating != nil {
		rating = *store.Rating
	}

	star1Count, star2Count, star3Count, star4Count, star5Count, err := s.storeReviewRepo.GetStoreRatingBreakdown(ctx, storeID)
	if err != nil {
		slog.Error("GetStoreDetail: failed to get rating breakdown", "store_id", storeID, "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgFindStoreReviewsFailed)
	}

	resp := &model.StoreResponse{
		StoreID:         store.StoreID,
		StoreName:       store.StoreName,
		StoreType:       store.StoreType,
		StoreStatus:     store.StoreStatus,
		StoreImagePath:  store.StoreImagePath,
		Address:         store.Address,
		Latitude:        store.Latitude,
		Longitude:       store.Longitude,
		PhoneNumber:     store.PhoneNumber,
		OpenTimes:       openTimeResponses,
		StoreCategories: storeCategoryResponses,
		Rating:          rating,
		ReviewCount:     store.ReviewCount,
		BehaviorScore:   store.BehaviorScore,
		IsVerify:        store.IsVerify,
		Star1Count:      star1Count,
		Star2Count:      star2Count,
		Star3Count:      star3Count,
		Star4Count:      star4Count,
		Star5Count:      star5Count,
	}

	if lat != nil && long != nil {
		d := utils.CalculateDistance(*lat, *long, store.Latitude, store.Longitude)
		resp.Distance = &d
		deliveryPrice := utils.CalculateDeliveryPrice(d)
		resp.DeliveryPrice = &deliveryPrice
	}

	return resp, nil
}

// CreateStore implements usecase.StoreUsecase.
func (s StoreUsecaseImpl) CreateStore(ctx context.Context, req *model.StoreCreateRequest) error {
	if err := s.txManager.Do(ctx, func(ctx context.Context) error {
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}
		// check profile is exist?
		profile, err := s.profileRepo.FindByProfileID(ctx, profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgProfileCannotFound)
		}
		if profile == nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		// check is this user already has own store
		existingStore, err := s.storeRepo.FindStoreByProfileID(ctx, profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
		}
		if existingStore != nil {
			return exceptions.NewConflictError(constants.MsgStoreAlreadyExist)
		}

		store := &entity.Store{
			ProfileID:   profileID,
			StoreType:   req.StoreType,
			StoreStatus: types.StoreStatusClose,
			StoreName:   req.StoreName,
			Address:     req.Address,
			Latitude:    req.Latitude,
			Longitude:   req.Longitude,
			PhoneNumber: req.PhoneNumber,
			IsVerify:    false,
		}

		if err = s.storeRepo.Create(ctx, store); err != nil {
			slog.Error("Failed to create store", "error", err)
			return exceptions.NewInternalServerError(constants.MsgInternalServerError)
		}

		for _, storeCategoryID := range req.StoreCategoryIDs {
			storeCategory, err := s.storeCategoryRepo.FindByStoreCategoryID(ctx, storeCategoryID)
			if err != nil {
				slog.Error("Failed to find store category", "storeCategoryID", storeCategoryID, "error", err)
				return exceptions.NewInternalServerError(constants.MsgStoreCategoryCannotFound)
			}

			if storeCategory == nil {
				slog.Error("Store category not found", "storeCategoryID", storeCategoryID)
				return exceptions.NewBadRequestError(constants.MsgStoreCategoryNotFound)
			}

			storeCategoryAssign := &entity.StoreCategoryAssignment{
				StoreCategoryID: int64(storeCategoryID),
				StoreID:         store.StoreID,
			}

			if err := s.storeCategoryAssignRepo.Create(ctx, storeCategoryAssign); err != nil {
				slog.Error("Failed to create store category assignment", "storeID", store.StoreID, "storeCategoryID", storeCategoryID, "error", err)
				return exceptions.NewInternalServerError(constants.MsgInternalServerError)
			}
		}

		for day := int64(1); day < 8; day++ {
			var openPtr, closePtr *time.Time
			for _, ot := range req.OpenTimes {
				if ot.DayOfWeek == day {
					openPtr = ot.OpenTime
					closePtr = ot.CloseTime
					break
				}
			}
			openTime := &entity.OpenTime{
				StoreID:   store.StoreID,
				DayOfWeek: day,
				Open:      openPtr,
				Close:     closePtr,
			}

			if err := s.openTimeRepo.CreateOpenTime(ctx, openTime); err != nil {
				slog.Error("Failed to create open time", "storeID", store.StoreID, "dayOfWeek", day, "error", err)
				return exceptions.NewInternalServerError(constants.MsgOpenTimeCreatedFail)
			}
		}

		return nil
	}); err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreCreatedFail)
	}
	s.notifyAdminsNewStoreRegistration(ctx)
	return nil
}

func (s StoreUsecaseImpl) notifyAdminsNewStoreRegistration(ctx context.Context) {
	if s.notificationUC == nil || s.adminRepo == nil {
		return
	}
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return
	}
	store, err := s.storeRepo.FindStoreByProfileID(ctx, profileID)
	if err != nil || store == nil {
		return
	}
	adminIDs, err := s.adminRepo.FindAllProfileIDs(ctx)
	if err != nil {
		slog.Warn("FindAllProfileIDs failed", "error", err)
		return
	}
	data := map[string]interface{}{
		"store_id":   store.StoreID,
		"store_name": store.StoreName,
	}
	for _, aid := range adminIDs {
		if err := s.notificationUC.CreateNotification(ctx, &model.NotificationCreateInput{
			ProfileID: aid,
			Role:      constants.RoleAdmin,
			Type:      constants.NotifTypeRegistrationStore,
			Title:     constants.NotifTitleRegistrationStore,
			Body:      constants.NotifBodyRegistrationStore(store.StoreName),
			Route:     constants.NotifRouteAdminStores,
			Data:      data,
		}); err != nil {
			slog.Warn("CreateNotification failed for admin", "admin_profile_id", aid, "error", err)
		}
	}
}

// UpdateStore implements usecase.StoreUsecase for store's owner
func (s StoreUsecaseImpl) UpdateStore(ctx context.Context, req *model.StoreUpdateRequest) error {
	// take note: can not access store ID from req.StoreID cuz we found storeID from profile ID instead
	if err := s.txManager.Do(ctx, func(ctx context.Context) error {
		// find store by profile id instead of store id (more secure)
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}
		store, err := s.storeRepo.FindStoreByProfileID(ctx, profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
		}
		if store == nil {
			return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
		}
		store.StoreType = req.StoreType
		store.StoreStatus = req.StoreStatus
		store.StoreName = req.StoreName
		store.Address = req.Address
		store.Latitude = req.Latitude
		store.Longitude = req.Longitude
		store.PhoneNumber = req.PhoneNumber

		// update StoreCategory if there is new value assign -> remove old data and create new one
		if len(req.StoreCategoryIDs) > 0 {
			if err := s.storeCategoryAssignRepo.HardDeleteAssignmentByStoreID(ctx, store.StoreID); err != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalServerError)
			}

			for _, storeCategoryID := range req.StoreCategoryIDs {
				storeCategory, err := s.storeCategoryRepo.FindByStoreCategoryID(ctx, storeCategoryID)
				if err != nil {
					return exceptions.NewInternalServerError(constants.MsgInternalServerError)
				}

				if storeCategory == nil {
					return exceptions.NewBadRequestError(constants.MsgNotFound)
				}

				assign := &entity.StoreCategoryAssignment{
					StoreCategoryID: int64(storeCategoryID),
					StoreID:         store.StoreID,
				}
				if err := s.storeCategoryAssignRepo.Create(ctx, assign); err != nil {
					return exceptions.NewInternalServerError(constants.MsgInternalServerError)
				}
			}
			// Preloaded slice still holds old IDs; Save(store) would re-insert and violate idx_store_category_assignment_pair.
			store.StoreCategoryAssignment = nil
		}

		// update opentime with opentime repository right?
		if len(req.OpenTimes) > 0 {
			for _, openTime := range req.OpenTimes {
				storeOpenTime, err := s.openTimeRepo.FindByDayOfWeekAndStoreID(ctx, openTime.DayOfWeek, store.StoreID)
				if err != nil {
					return exceptions.NewInternalServerError(constants.MsgInternalServerError)
				}
				if storeOpenTime == nil {
					// Legacy/partial data compatibility:
					// if day row does not exist yet, create it instead of failing the whole update.
					newOpenTime := &entity.OpenTime{
						StoreID:   store.StoreID,
						DayOfWeek: openTime.DayOfWeek,
						Open:      openTime.OpenTime,
						Close:     openTime.CloseTime,
					}
					if err := s.openTimeRepo.CreateOpenTime(ctx, newOpenTime); err != nil {
						return exceptions.NewInternalServerError(constants.MsgInternalServerError)
					}
					continue
				}
				ot := &entity.OpenTime{
					OpenTimeID: storeOpenTime.OpenTimeID,
					StoreID:    storeOpenTime.StoreID,
					DayOfWeek:  openTime.DayOfWeek,
					Open:       openTime.OpenTime,
					Close:      openTime.CloseTime,
				}

				if err := s.openTimeRepo.UpdateOpenTime(ctx, ot); err != nil {
					return exceptions.NewInternalServerError(constants.MsgInternalServerError)
				}
			}
		}

		// update with .save() in store repository
		if err := s.storeRepo.Update(ctx, store); err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalServerError)
		}

		return nil
	}); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	return nil
}

// UpdateMenuImage implements usecase.MenuUsecase.
func (s StoreUsecaseImpl) UpdateStoreImage(ctx context.Context, req *model.UpdateStoreImageRequest) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	// check menuID is exist
	store, err := s.storeRepo.FindStoreByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
	}

	if store == nil {
		return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	}

	var objectKey string
	var oldImageURL string

	// use existing image path
	oldImageURL = store.StoreImagePath
	if oldImageURL != "" && req.StoreImage != nil {
		if err := s.minioClient.DeleteFile(ctx, oldImageURL); err != nil {
			slog.Error("Failed to delete old store image", "error", err)
			// Continue even if delete fails, as we'll overwrite with new image
		}
	}

	if req.StoreImage != nil {
		objectKey = utils.GenerateObjectKey(constants.StoreImagePath, profileID.String(), req.StoreImage.FileName)
		_, err = s.minioClient.UploadFile(ctx, objectKey, req.StoreImage.FileData, req.StoreImage.ContentType)
		if err != nil {
			slog.Error("Failed to upload store image", "error", err)
		}
	}

	if objectKey != "" {
		store.StoreImagePath = objectKey

		updatedData := map[string]interface{}{
			"store_image_path": objectKey,
		}

		if err := s.storeRepo.UpdateFields(ctx, store.StoreID, updatedData); err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}
	}
	return nil
}

func (s StoreUsecaseImpl) DeleteStoreImage(ctx context.Context) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	store, err := s.storeRepo.FindStoreByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
	}
	if store == nil {
		return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	}

	if store.StoreImagePath != "" {
		if err := s.minioClient.DeleteFile(ctx, store.StoreImagePath); err != nil {
			slog.Error("Failed to delete store image", "error", err)
		}
	}

	if err := s.storeRepo.UpdateFields(ctx, store.StoreID, map[string]interface{}{
		"store_image_path": "",
	}); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	return nil
}

// FindStorePagination implements usecase.StoreUsecase.
func (s StoreUsecaseImpl) FindStorePagination(ctx context.Context, req *model.FindStorePaginationRequest) (*model.FindStorePaginationResponse, error) {
	var stores []*entity.Store
	var totalCount int64
	var err error
	var distanceMap map[int64]float64

	// Execute pagination based on type
	if req.IsOffsetPagination() {
		// If location is provided, sort by nearest first (ignore sort_by/sort_type)
		if req.Latitude != nil && req.Longitude != nil {
			stores, distanceMap, totalCount, err = s.storeRepo.FindStoresWithOffsetPaginationAndLocation(
				ctx,
				req.GetOffsetOptions(),
				*req.Latitude,
				*req.Longitude,
				nil, // radiusKm: nil means no distance limit (bbox default 200km)
			)
		} else {
			stores, totalCount, err = s.storeRepo.FindStoresWithOffsetPagination(ctx, req.GetOffsetOptions())
		}
	} else {
		return nil, exceptions.NewBadRequestError("Invalid pagination type")
	}

	if err != nil {
		slog.Error("Error finding stores with pagination", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	// Convert entities to response models
	storeResponses := make([]model.StoreResponse, len(stores))
	for i, store := range stores {
		openTimeResponses := make([]model.OpenTimeResponse, len(store.OpenTime))
		for i, opentime := range store.OpenTime {
			openTimeResponses[i] = model.OpenTimeResponse{
				DayOfWeek: opentime.DayOfWeek,
				OpenTime:  opentime.Open,
				CloseTime: opentime.Close,
			}
		}
		storeCategoryResponses := make([]model.StoreCategoriesResponse, len(store.StoreCategoryAssignment))
		for i, storeCategoryAssign := range store.StoreCategoryAssignment {
			storeCategoryResponses[i] = model.StoreCategoriesResponse{
				StoreCategoryID:   storeCategoryAssign.StoreCategoryID,
				StoreCategoryName: storeCategoryAssign.StoreCategory.CategoryName,
				StoreCategoryDesc: storeCategoryAssign.StoreCategory.CategoryDesc,
			}
		}

		rating := 0.0
		if store.Rating != nil {
			rating = *store.Rating
		}

		storeResponses[i] = model.StoreResponse{
			StoreID:         store.StoreID,
			StoreName:       store.StoreName,
			StoreType:       store.StoreType,
			StoreStatus:     store.StoreStatus,
			StoreImagePath:  store.StoreImagePath,
			Address:         store.Address,
			Latitude:        store.Latitude,
			Longitude:       store.Longitude,
			PhoneNumber:     store.PhoneNumber,
			OpenTimes:       openTimeResponses,
			StoreCategories: storeCategoryResponses,
			Rating:          rating,
			ReviewCount:     store.ReviewCount,
			BehaviorScore:   store.BehaviorScore,
			IsVerify:        store.IsVerify,
		}
		if distanceMap != nil {
			if d, ok := distanceMap[store.StoreID]; ok {
				dd := d
				storeResponses[i].Distance = &dd
				deliveryPrice := utils.CalculateDeliveryPrice(d)
				storeResponses[i].DeliveryPrice = &deliveryPrice
			}
		}
	}

	// Create response with universal pagination
	response := &model.FindStorePaginationResponse{
		Stores: storeResponses,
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

// AdminUpdateVerifyStatus implements usecase.StoreUsecase.
func (s StoreUsecaseImpl) AdminUpdateVerifyStatus(ctx context.Context, storeID int64, isVerify bool) error {
	store, err := s.storeRepo.FindStoreByStoreID(ctx, storeID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
	}
	if store == nil {
		return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	}
	wasVerified := store.IsVerify

	if err := s.storeRepo.AdminUpdateVerifyStatus(ctx, storeID, isVerify); err != nil {
		return exceptions.NewInternalServerError(constants.MsgIsVerifyUpdatedFail)
	}
	if s.notificationUC != nil && !wasVerified && isVerify {
		data := map[string]interface{}{
			"store_id": storeID,
		}
		if err := s.notificationUC.CreateNotification(ctx, &model.NotificationCreateInput{
			ProfileID: store.ProfileID,
			Role:      constants.RoleStore,
			Type:      constants.NotifTypeVerifyStore,
			Title:     constants.NotifTitleVerifyStore,
			Body:      constants.NotifBodyVerifyStore,
			Route:     constants.NotifRouteStoreInfo,
			Data:      data,
		}); err != nil {
			slog.Warn("CreateNotification failed for store verify", "store_id", storeID, "error", err)
		}
	}
	return nil
}

// AdminDeleteStore implements usecase.StoreUsecase.
func (s StoreUsecaseImpl) AdminDeleteStore(ctx context.Context, storeID int64) error {
	store, err := s.storeRepo.FindStoreByStoreID(ctx, storeID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
	}
	if store == nil {
		return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	}
	if err := s.storeRepo.SoftDelete(ctx, storeID); err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreDeletedFail)
	}
	return nil
}

// DeleteOwnStore implements usecase.StoreUsecase.
func (s StoreUsecaseImpl) DeleteOwnStore(ctx context.Context) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	store, err := s.storeRepo.FindStoreByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
	}
	if store == nil {
		return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	}
	if err := s.storeRepo.SoftDelete(ctx, store.StoreID); err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreDeletedFail)
	}
	return nil
}

// GetRecommendations implements usecase.StoreUsecase. Profile from utils.GetProfileIDFromContext; candidates from lat/long via repo (nearest first). radiusKm is defined in method (nil = no radius limit). k and candidate limit are fixed in method.
func (s StoreUsecaseImpl) GetRecommendations(ctx context.Context, lat, long *float64) ([]*model.StoreResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	profileIDStr := profileID.String()

	k := 5
	candidateLimit := k * 5
	radiusKm := constants.DefaultRecommendationRadiusKm

	var candidateStoreIDs []int64
	if lat != nil && long != nil {
		var stores []*entity.Store
		if radiusKm > 0 {
			stores, err = s.storeRepo.ListActiveStoresNearestFirstWithRadius(ctx, *lat, *long, radiusKm, candidateLimit)
		} else {
			stores, err = s.storeRepo.ListActiveStoresNearestFirst(ctx, *lat, *long, candidateLimit)
		}
		if err != nil {
			return nil, err
		}
		candidateStoreIDs = make([]int64, 0, len(stores))
		for _, st := range stores {
			candidateStoreIDs = append(candidateStoreIDs, st.StoreID)
		}
	}
	// Age, hour, and gender are REQUIRED for recommendations
	profile, err := s.profileRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return nil, err
	}
	if profile == nil {
		return nil, exceptions.NewNotFoundError("profile not found")
	}

	// Use helper methods from Profile entity - no need to check nil manually
	ageInt, err := profile.GetAge()
	if err != nil {
		return nil, exceptions.NewBadRequestError(err.Error() + " for recommendations")
	}
	age := &ageInt

	h := time.Now().Hour()
	hour := &h

	gender, err := profile.GetGender()
	if err != nil {
		return nil, exceptions.NewBadRequestError(err.Error() + " for recommendations")
	}

	recommendedStoreIDs, err := s.recommendation.GetRestaurantRecommendations(ctx, profileIDStr, k, candidateStoreIDs, age, hour, gender)
	if err != nil {
		return nil, err
	}
	if len(recommendedStoreIDs) == 0 {
		return []*model.StoreResponse{}, nil
	}

	stores, err := s.storeRepo.FindStoresByStoreIDs(ctx, recommendedStoreIDs)
	if err != nil {
		return nil, err
	}

	// Create map for quick lookup and preserve recommendation order
	storeMap := make(map[int64]*entity.Store, len(stores))
	for _, st := range stores {
		storeMap[st.StoreID] = st
	}

	// Build responses in recommendation order
	responses := make([]*model.StoreResponse, 0, len(recommendedStoreIDs))
	for _, storeID := range recommendedStoreIDs {
		store, ok := storeMap[storeID]
		if !ok {
			continue // Skip if store not found
		}

		openTimeResponses := make([]model.OpenTimeResponse, len(store.OpenTime))
		for i, opentime := range store.OpenTime {
			openTimeResponses[i] = model.OpenTimeResponse{
				DayOfWeek: opentime.DayOfWeek,
				OpenTime:  opentime.Open,
				CloseTime: opentime.Close,
			}
		}
		storeCategoryResponses := make([]model.StoreCategoriesResponse, len(store.StoreCategoryAssignment))
		for i, storeCategoryAssign := range store.StoreCategoryAssignment {
			storeCategoryResponses[i] = model.StoreCategoriesResponse{
				StoreCategoryID:   storeCategoryAssign.StoreCategoryID,
				StoreCategoryName: storeCategoryAssign.StoreCategory.CategoryName,
				StoreCategoryDesc: storeCategoryAssign.StoreCategory.CategoryDesc,
			}
		}

		rating := 0.0
		if store.Rating != nil {
			rating = *store.Rating
		}

		var distPtr *float64
		var deliveryPricePtr *float64
		if lat != nil && long != nil {
			d := utils.CalculateDistance(*lat, *long, store.Latitude, store.Longitude)
			distPtr = &d
			dp := utils.CalculateDeliveryPrice(d)
			deliveryPricePtr = &dp
		}

		responses = append(responses, &model.StoreResponse{
			StoreID:         store.StoreID,
			StoreName:       store.StoreName,
			StoreType:       store.StoreType,
			StoreStatus:     store.StoreStatus,
			StoreImagePath:  store.StoreImagePath,
			Address:         store.Address,
			Latitude:        store.Latitude,
			Longitude:       store.Longitude,
			PhoneNumber:     store.PhoneNumber,
			OpenTimes:       openTimeResponses,
			StoreCategories: storeCategoryResponses,
			Rating:          rating,
			ReviewCount:     store.ReviewCount,
			BehaviorScore:   store.BehaviorScore,
			IsVerify:        store.IsVerify,
			Distance:        distPtr,
			DeliveryPrice:   deliveryPricePtr,
		})
	}

	return responses, nil
}
