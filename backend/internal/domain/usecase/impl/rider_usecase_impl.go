package usecase

import (
	"context"
	"log/slog"
	"math"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type RiderUsecaseImpl struct {
	riderRepo         repository.RiderRepository
	riderDocumentRepo repository.RiderDocumentRepository
	orderRepo         repository.OrderRepository
	minioClient       service.MinIOClientService
	notificationUC    usecase.NotificationUsecase
	adminRepo         repository.AdminRepository
}

func NewRiderUsecaseImpl(riderRepo repository.RiderRepository, riderDocumentRepo repository.RiderDocumentRepository, orderRepo repository.OrderRepository, minioClient service.MinIOClientService, notificationUC usecase.NotificationUsecase, adminRepo repository.AdminRepository) usecase.RiderUsecase {
	return &RiderUsecaseImpl{
		riderRepo:         riderRepo,
		riderDocumentRepo: riderDocumentRepo,
		orderRepo:         orderRepo,
		minioClient:       minioClient,
		notificationUC:    notificationUC,
		adminRepo:         adminRepo,
	}
}

// GetRiderInfo implements usecase.RiderUsecase.
func (r *RiderUsecaseImpl) GetRiderInfo(ctx context.Context) (*model.RiderDetailResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	rider, err := r.riderRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgRiderCannotFound)
	}
	if rider == nil {
		return nil, exceptions.NewNotFoundError(constants.MsgRiderNotFound)
	}
	startBangkok, endBangkok := utils.DayRangeBangkok(time.Now())
	todayEarnings, err := r.orderRepo.SumRiderTransportEarningsBetween(ctx, rider.RiderID, startBangkok, endBangkok)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	todayEarnings = math.Round(todayEarnings*100) / 100
	phoneNumber := ""
	if rider.Profile != nil {
		phoneNumber = rider.Profile.PhoneNumber
	}
	var profileImageURL *string
	if rider.ProfileImageURL != nil && *rider.ProfileImageURL != "" {
		profileImageURL = rider.ProfileImageURL
	}
	return &model.RiderDetailResponse{
		RiderID:         rider.RiderID,
		ProfileID:       rider.ProfileID,
		FirstName:       rider.FirstName,
		LastName:        rider.LastName,
		RiderFullName:   rider.GetFullName(),
		StudentID:       rider.StudentID,
		Faculty:         rider.Faculty,
		Department:      rider.Department,
		PhoneNumber:     phoneNumber,
		Rating:          rider.Rating,
		BehaviorScore:   rider.BehaviorScore,
		IsVerify:        rider.IsVerify,
		ProfileImageURL: profileImageURL,
		TodayEarnings:   todayEarnings,
	}, nil
}

func (r *RiderUsecaseImpl) UpdateRiderProfileImage(ctx context.Context, req *model.UpdateRiderProfileImageRequest) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	rider, err := r.riderRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgRiderCannotFound)
	}
	if rider == nil {
		return exceptions.NewNotFoundError(constants.MsgRiderNotFound)
	}

	if rider.ProfileImageURL != nil && *rider.ProfileImageURL != "" && req.ProfileImage != nil {
		if err := r.minioClient.DeleteFile(ctx, *rider.ProfileImageURL); err != nil {
			slog.Error("Failed to delete old rider profile image", "error", err)
		}
	}

	objectKey := utils.GenerateObjectKey(constants.RiderProfileImagePath, profileID.String(), req.ProfileImage.FileName)
	if _, err := r.minioClient.UploadFile(ctx, objectKey, req.ProfileImage.FileData, req.ProfileImage.ContentType); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	if err := r.riderRepo.UpdateFields(ctx, rider.RiderID, map[string]interface{}{
		"profile_image_url": objectKey,
	}); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	return nil
}

func (r *RiderUsecaseImpl) DeleteRiderProfileImage(ctx context.Context) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	rider, err := r.riderRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgRiderCannotFound)
	}
	if rider == nil {
		return exceptions.NewNotFoundError(constants.MsgRiderNotFound)
	}

	if rider.ProfileImageURL != nil && *rider.ProfileImageURL != "" {
		if err := r.minioClient.DeleteFile(ctx, *rider.ProfileImageURL); err != nil {
			slog.Error("Failed to delete rider profile image", "error", err)
		}
	}

	if err := r.riderRepo.UpdateFields(ctx, rider.RiderID, map[string]interface{}{
		"profile_image_url": nil,
	}); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	return nil
}

// ValidateCanSetRiderReady implements usecase.RiderUsecase.
func (r *RiderUsecaseImpl) ValidateCanSetRiderReady(ctx context.Context, profileID uuid.UUID) error {
	rider, err := r.riderRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgRiderCannotFound)
	}
	if rider == nil {
		return exceptions.NewForbiddenError("Only riders can set ready status")
	}
	now := time.Now().UTC()
	if rider.BannedUntil != nil && rider.BannedUntil.After(now) {
		return exceptions.NewForbiddenError("You cannot set ready status while banned")
	}
	return nil
}

// AdminUpdateVerifyStatus implements usecase.RiderUsecase.
func (r *RiderUsecaseImpl) AdminUpdateVerifyStatus(ctx context.Context, riderID int64, isVerify bool) error {
	riderEntity, err := r.riderRepo.FindByID(ctx, riderID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgRiderCannotFound)
	}
	if riderEntity == nil {
		return exceptions.NewNotFoundError(constants.MsgRiderNotFound)
	}
	wasVerified := riderEntity.IsVerify

	if err := r.riderRepo.AdminUpdateVerifyStatus(ctx, riderID, isVerify); err != nil {
		return exceptions.NewInternalServerError(constants.MsgIsVerifyUpdatedFail)
	}
	if r.notificationUC != nil && !wasVerified && isVerify {
		data := map[string]interface{}{
			"rider_id": riderID,
		}
		if err := r.notificationUC.CreateNotification(ctx, &model.NotificationCreateInput{
			ProfileID: riderEntity.ProfileID,
			Role:      constants.RoleRider,
			Type:      constants.NotifTypeVerifyRider,
			Title:     constants.NotifTitleVerifyRider,
			Body:      constants.NotifBodyVerifyRider,
			Route:     constants.NotifRouteRiderInfo,
			Data:      data,
		}); err != nil {
			slog.Warn("CreateNotification failed for rider verify", "rider_id", riderID, "error", err)
		}
	}
	return nil
}

// Create implements usecase.RiderUsecase.
func (r *RiderUsecaseImpl) Create(ctx context.Context, req *model.CreateRiderRequest) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	// check is already be rider
	existing, err := r.riderRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgRiderCannotFound)
	}
	if existing != nil {
		return exceptions.NewBadRequestError(constants.MsgRiderAlreadyExist)
	}

	// at least student card front is required
	if req.StudentCardFront == nil {
		return exceptions.NewBadRequestError("student_card_front is required")
	}

	rider := &entity.Rider{
		ProfileID:  profileID,
		FirstName:  req.FirstName,
		LastName:   req.LastName,
		StudentID:  req.StudentID,
		Faculty:    req.Faculty,
		Department: req.Department,
	}

	if err := r.riderRepo.Create(ctx, rider); err != nil {
		return exceptions.NewInternalServerError(constants.MsgRiderCreatedFail)
	}

	// upload each document and create RiderDocument records
	documents := []struct {
		docType types.RiderDocumentType
		file    *model.FormFileData
	}{
		{types.DocumentTypeStudentCardFront, req.StudentCardFront},
		{types.DocumentTypeStudentCardBack, req.StudentCardBack},
		{types.DocumentTypeNationalIDFront, req.NationalIDFront},
		{types.DocumentTypeNationalIDBack, req.NationalIDBack},
	}
	for _, d := range documents {
		if d.file == nil {
			continue
		}
		objectKey := utils.GenerateRiderDocumentObjectKey(rider.RiderID, string(d.docType), d.file.FileName)
		if _, err = r.minioClient.UploadFile(ctx, objectKey, d.file.FileData, d.file.ContentType); err != nil {
			slog.Error("Failed to upload rider document", "documentType", d.docType, "error", err)
			return exceptions.NewInternalServerError(constants.MsgRiderCreatedFail)
		}
		doc := &entity.RiderDocument{
			RiderID:      rider.RiderID,
			DocumentType: d.docType,
			FilePath:     objectKey,
		}
		if err := r.riderDocumentRepo.Create(ctx, doc); err != nil {
			slog.Error("Failed to create rider document record", "error", err)
			return exceptions.NewInternalServerError(constants.MsgRiderCreatedFail)
		}
	}
	r.notifyAdminsNewRiderRegistration(ctx, rider)
	return nil
}

func (r *RiderUsecaseImpl) notifyAdminsNewRiderRegistration(ctx context.Context, rider *entity.Rider) {
	if r.notificationUC == nil || r.adminRepo == nil {
		return
	}
	adminIDs, err := r.adminRepo.FindAllProfileIDs(ctx)
	if err != nil {
		slog.Warn("FindAllProfileIDs failed", "error", err)
		return
	}
	fullName := rider.GetFullName()
	data := map[string]interface{}{
		"rider_id": rider.RiderID,
	}
	for _, aid := range adminIDs {
		if err := r.notificationUC.CreateNotification(ctx, &model.NotificationCreateInput{
			ProfileID: aid,
			Role:      constants.RoleAdmin,
			Type:      constants.NotifTypeRegistrationRider,
			Title:     constants.NotifTitleRegistrationRider,
			Body:      constants.NotifBodyRegistrationRider(fullName),
			Route:     constants.NotifRouteAdminRiders,
			Data:      data,
		}); err != nil {
			slog.Warn("CreateNotification failed for admin", "admin_profile_id", aid, "error", err)
		}
	}
}
