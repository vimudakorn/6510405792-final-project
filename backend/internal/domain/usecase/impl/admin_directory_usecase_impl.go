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
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type AdminDirectoryUsecaseImpl struct {
	userRepo    repository.UserRepository
	storeRepo   repository.StoreRepository
	riderRepo   repository.RiderRepository
	adminRepo   repository.AdminRepository
	minioClient service.MinIOClientService
}

func NewAdminDirectoryUsecaseImpl(
	userRepo repository.UserRepository,
	storeRepo repository.StoreRepository,
	riderRepo repository.RiderRepository,
	adminRepo repository.AdminRepository,
	minioClient service.MinIOClientService,
) usecase.AdminDirectoryUsecase {
	return AdminDirectoryUsecaseImpl{
		userRepo:    userRepo,
		storeRepo:   storeRepo,
		riderRepo:   riderRepo,
		adminRepo:   adminRepo,
		minioClient: minioClient,
	}
}

func profileToAdminSummary(p *entity.Profile) *model.AdminDirectoryProfileSummary {
	if p == nil {
		return nil
	}
	return &model.AdminDirectoryProfileSummary{
		ProfileID:       p.ProfileID,
		FirstName:       p.FirstName,
		LastName:        p.LastName,
		Email:           p.Email,
		PhoneNumber:     p.PhoneNumber,
		ProfileImageURL: p.ProfileImageURL,
	}
}

func adminToAdminSummary(a *entity.Admin) *model.AdminDirectoryProfileSummary {
	if a == nil || a.Profile == nil {
		return nil
	}
	return &model.AdminDirectoryProfileSummary{
		ProfileID:       a.Profile.ProfileID,
		FirstName:       a.FirstName,
		LastName:        a.LastName,
		Email:           a.Profile.Email,
		PhoneNumber:     a.Profile.PhoneNumber,
		ProfileImageURL: a.ProfileImageURL,
	}
}

func mapStoreEntityToAdminDirectoryStore(store *entity.Store) model.AdminDirectoryStore {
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
	var deletedAt *time.Time
	if store.DeletedAt.Valid {
		t := store.DeletedAt.Time
		deletedAt = &t
	}
	return model.AdminDirectoryStore{
		StoreResponse: model.StoreResponse{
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
		},
		Active:    store.Active,
		DeletedAt: deletedAt,
	}
}

func (a AdminDirectoryUsecaseImpl) GetMyAdminInfo(ctx context.Context) (*model.AdminDirectoryAdminRow, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	admin, err := a.adminRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		slog.Error("admin GetMyAdminInfo", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgAdminCannotFound)
	}
	if admin == nil {
		return nil, exceptions.NewNotFoundError(constants.MsgAdminNotFound)
	}
	return &model.AdminDirectoryAdminRow{
		AdminID:   admin.AdminID,
		ProfileID: admin.ProfileID,
		FirstName: admin.FirstName,
		LastName:  admin.LastName,
		Active:    admin.Active,
		CreatedAt: admin.CreatedAt,
		Profile:   adminToAdminSummary(admin),
	}, nil
}

func (a AdminDirectoryUsecaseImpl) UpdateMyAdminProfile(ctx context.Context, req *model.UpdateAdminProfileRequest) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	admin, err := a.adminRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		slog.Error("admin UpdateMyAdminProfile", "error", err)
		return exceptions.NewInternalServerError(constants.MsgAdminCannotFound)
	}
	if admin == nil {
		return exceptions.NewNotFoundError(constants.MsgAdminNotFound)
	}

	data := map[string]interface{}{}
	if req.FirstName != "" {
		data["first_name"] = req.FirstName
	}
	if req.LastName != "" {
		data["last_name"] = req.LastName
	}
	if len(data) == 0 {
		return exceptions.NewBadRequestError(constants.MsgBadRequest)
	}

	if err := a.adminRepo.UpdateFields(ctx, admin.AdminID, data); err != nil {
		slog.Error("admin UpdateMyAdminProfile update", "error", err)
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	return nil
}

func (a AdminDirectoryUsecaseImpl) UpdateMyAdminProfileImage(ctx context.Context, req *model.UpdateAdminProfileImageRequest) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	admin, err := a.adminRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		slog.Error("admin UpdateMyAdminProfileImage", "error", err)
		return exceptions.NewInternalServerError(constants.MsgAdminCannotFound)
	}
	if admin == nil {
		return exceptions.NewNotFoundError(constants.MsgAdminNotFound)
	}

	if admin.ProfileImageURL != "" && req.ProfileImage != nil {
		if err := a.minioClient.DeleteFile(ctx, admin.ProfileImageURL); err != nil {
			slog.Error("Failed to delete old admin profile image", "error", err)
		}
	}

	objectKey := utils.GenerateObjectKey(constants.AdminProfileImagePath, profileID.String(), req.ProfileImage.FileName)
	if _, err := a.minioClient.UploadFile(ctx, objectKey, req.ProfileImage.FileData, req.ProfileImage.ContentType); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	if err := a.adminRepo.UpdateFields(ctx, admin.AdminID, map[string]interface{}{
		"profile_image_url": objectKey,
	}); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	return nil
}

func (a AdminDirectoryUsecaseImpl) DeleteMyAdminProfileImage(ctx context.Context) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	admin, err := a.adminRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		slog.Error("admin DeleteMyAdminProfileImage", "error", err)
		return exceptions.NewInternalServerError(constants.MsgAdminCannotFound)
	}
	if admin == nil {
		return exceptions.NewNotFoundError(constants.MsgAdminNotFound)
	}

	if admin.ProfileImageURL != "" {
		if err := a.minioClient.DeleteFile(ctx, admin.ProfileImageURL); err != nil {
			slog.Error("Failed to delete admin profile image", "error", err)
		}
	}

	if err := a.adminRepo.UpdateFields(ctx, admin.AdminID, map[string]interface{}{
		"profile_image_url": "",
	}); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	return nil
}

func (a AdminDirectoryUsecaseImpl) ListUsers(ctx context.Context, req *model.FindAdminListPaginationRequest) (*model.AdminUserListResponse, error) {
	if !req.IsOffsetPagination() {
		return nil, exceptions.NewBadRequestError("Invalid pagination type")
	}
	opts := req.GetOffsetOptions()
	users, total, err := a.userRepo.FindAllWithOffsetPagination(ctx, opts)
	if err != nil {
		slog.Error("admin ListUsers", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	out := make([]model.AdminDirectoryUser, len(users))
	for i, u := range users {
		item := model.AdminDirectoryUser{
			UserID:    u.UserID,
			Email:     u.Email,
			Active:    u.Active,
			CreatedAt: u.CreatedAt,
			Profile:   profileToAdminSummary(u.Profile),
		}
		out[i] = item
	}
	return &model.AdminUserListResponse{
		Users:      out,
		Pagination: offset_pagination.NewOffsetPaginationDto(int(total), opts),
	}, nil
}

func (a AdminDirectoryUsecaseImpl) ListStores(ctx context.Context, req *model.FindAdminListPaginationRequest) (*model.AdminStoreListResponse, error) {
	if !req.IsOffsetPagination() {
		return nil, exceptions.NewBadRequestError("Invalid pagination type")
	}
	opts := req.GetOffsetOptions()
	stores, total, err := a.storeRepo.FindAllStoresAdminOffsetPagination(ctx, opts)
	if err != nil {
		slog.Error("admin ListStores", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	out := make([]model.AdminDirectoryStore, len(stores))
	for i, s := range stores {
		out[i] = mapStoreEntityToAdminDirectoryStore(s)
	}
	return &model.AdminStoreListResponse{
		Stores:     out,
		Pagination: offset_pagination.NewOffsetPaginationDto(int(total), opts),
	}, nil
}

func (a AdminDirectoryUsecaseImpl) ListRiders(ctx context.Context, req *model.FindAdminListPaginationRequest) (*model.AdminRiderListResponse, error) {
	if !req.IsOffsetPagination() {
		return nil, exceptions.NewBadRequestError("Invalid pagination type")
	}
	opts := req.GetOffsetOptions()
	riders, total, err := a.riderRepo.FindAllWithOffsetPagination(ctx, opts)
	if err != nil {
		slog.Error("admin ListRiders", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	out := make([]model.AdminDirectoryRider, len(riders))
	for i, r := range riders {
		out[i] = model.AdminDirectoryRider{
			RiderID:         r.RiderID,
			ProfileID:       r.ProfileID,
			FirstName:       r.FirstName,
			LastName:        r.LastName,
			StudentID:       r.StudentID,
			Faculty:         r.Faculty,
			Department:      r.Department,
			IsVerify:        r.IsVerify,
			Active:          r.Active,
			CreatedAt:       r.CreatedAt,
			Rating:          r.Rating,
			ProfileImageURL: r.ProfileImageURL,
			Profile:         profileToAdminSummary(r.Profile),
		}
	}
	return &model.AdminRiderListResponse{
		Riders:     out,
		Pagination: offset_pagination.NewOffsetPaginationDto(int(total), opts),
	}, nil
}

func (a AdminDirectoryUsecaseImpl) ListAdmins(ctx context.Context, req *model.FindAdminListPaginationRequest) (*model.AdminAdminListResponse, error) {
	if !req.IsOffsetPagination() {
		return nil, exceptions.NewBadRequestError("Invalid pagination type")
	}
	opts := req.GetOffsetOptions()
	admins, total, err := a.adminRepo.FindAllWithOffsetPagination(ctx, opts)
	if err != nil {
		slog.Error("admin ListAdmins", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	out := make([]model.AdminDirectoryAdminRow, len(admins))
	for i, ad := range admins {
		out[i] = model.AdminDirectoryAdminRow{
			AdminID:   ad.AdminID,
			ProfileID: ad.ProfileID,
			FirstName: ad.FirstName,
			LastName:  ad.LastName,
			Active:    ad.Active,
			CreatedAt: ad.CreatedAt,
			Profile:   adminToAdminSummary(ad),
		}
	}
	return &model.AdminAdminListResponse{
		Admins:     out,
		Pagination: offset_pagination.NewOffsetPaginationDto(int(total), opts),
	}, nil
}
