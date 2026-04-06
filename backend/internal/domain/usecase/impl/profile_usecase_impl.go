package usecase

import (
	"context"
	"log/slog"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type ProfileUsecaseImpl struct {
	profileRepo repository.ProfileRepository
	minioClient service.MinIOClientService
}

func NewProfileUsecaseImpl(profileRepo repository.ProfileRepository, minioClient service.MinIOClientService) usecase.ProfileUsecase {
	return &ProfileUsecaseImpl{
		profileRepo: profileRepo,
		minioClient: minioClient,
	}
}

func (p *ProfileUsecaseImpl) GetProfileInfo(ctx context.Context) (*model.ProfileInfoResponse, error) {
	// Get ProfileID from context (set by sessionMiddleware.ValidateSession)
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	profile, err := p.profileRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	if profile == nil {
		return nil, exceptions.NewNotFoundError(constants.MsgNotFound)
	}

	// Build response safely with nil checks
	response := &model.ProfileInfoResponse{
		FirstName:       profile.FirstName,
		LastName:        profile.LastName,
		FullName:        profile.GetFullName(),
		Email:           profile.Email,
		ProfileImageURL: profile.ProfileImageURL,
		DOB:             profile.DOB,
		Gender:          profile.Gender,
		PhoneNumber:     profile.PhoneNumber,
		BehaviorScore:   profile.BehaviorScore,
	}

	return response, nil
}

func (p *ProfileUsecaseImpl) UpdateProfile(ctx context.Context, req *model.UpdateProfileRequest) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	profile, err := p.profileRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	if profile == nil {
		return exceptions.NewNotFoundError(constants.MsgNotFound)
	}

	updated := false
	if req.FirstName != "" {
		profile.FirstName = req.FirstName
		updated = true
	}
	if req.LastName != "" {
		profile.LastName = req.LastName
		updated = true
	}
	if req.DOB != nil {
		profile.DOB = req.DOB
		updated = true
	}
	if req.Gender != nil {
		profile.Gender = req.Gender
		updated = true
	}
	if req.PhoneNumber != "" {
		profile.PhoneNumber = req.PhoneNumber
		updated = true
	}

	if !updated {
		return exceptions.NewBadRequestError(constants.MsgBadRequest)
	}

	if err := p.profileRepo.Update(ctx, profile); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	return nil
}

func (p *ProfileUsecaseImpl) UpdateProfileImage(ctx context.Context, req *model.UpdateProfileImageRequest) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	profile, err := p.profileRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	if profile == nil {
		return exceptions.NewNotFoundError(constants.MsgNotFound)
	}

	oldImageURL := profile.ProfileImageURL
	if oldImageURL != "" && req.ProfileImage != nil {
		if err := p.minioClient.DeleteFile(ctx, oldImageURL); err != nil {
			slog.Error("Failed to delete old profile image", "error", err)
		}
	}

	objectKey := utils.GenerateObjectKey(constants.ProfileImagePath, profileID.String(), req.ProfileImage.FileName)
	if _, err := p.minioClient.UploadFile(ctx, objectKey, req.ProfileImage.FileData, req.ProfileImage.ContentType); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	profile.ProfileImageURL = objectKey
	if err := p.profileRepo.Update(ctx, profile); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	return nil
}

func (p *ProfileUsecaseImpl) DeleteProfileImage(ctx context.Context) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	profile, err := p.profileRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	if profile == nil {
		return exceptions.NewNotFoundError(constants.MsgNotFound)
	}

	if profile.ProfileImageURL != "" {
		if err := p.minioClient.DeleteFile(ctx, profile.ProfileImageURL); err != nil {
			slog.Error("Failed to delete profile image", "error", err)
		}
	}

	profile.ProfileImageURL = ""
	if err := p.profileRepo.Update(ctx, profile); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	return nil
}
