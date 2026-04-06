package usecase

import (
	"context"
	"log/slog"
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

type AuthUsecaseImpl struct {
	userRepo      repository.UserRepository
	profileRepo   repository.ProfileRepository
	adminRepo     repository.AdminRepository
	storeRepo     repository.StoreRepository
	riderRepo     repository.RiderRepository
	txManager     service.TransactionService
	argonService  service.ArgonService
	jwtService    service.JWTService
	googleService service.GoogleService
	minioClient   service.MinIOClientService
}

func NewAuthUsecaseImpl(userRepo repository.UserRepository, profileRepo repository.ProfileRepository, adminRepo repository.AdminRepository, storeRepo repository.StoreRepository, riderRepo repository.RiderRepository, txManager service.TransactionService, argonService service.ArgonService, jwtService service.JWTService, googleService service.GoogleService, minIOClient service.MinIOClientService) usecase.AuthUsecase {
	return &AuthUsecaseImpl{
		userRepo:      userRepo,
		profileRepo:   profileRepo,
		adminRepo:     adminRepo,
		storeRepo:     storeRepo,
		riderRepo:     riderRepo,
		txManager:     txManager,
		argonService:  argonService,
		jwtService:    jwtService,
		googleService: googleService,
		minioClient:   minIOClient,
	}
}

// Login implements usecase.AuthUsecase.
func (a *AuthUsecaseImpl) Login(ctx context.Context, req *model.LoginRequest) (*model.TokenResponse, error) {
	var (
		accessToken  string
		refreshToken string
	)

	if err := a.txManager.Do(ctx, func(ctx context.Context) error {
		user, err := a.userRepo.FindByEmail(ctx, req.Email)
		if err != nil {
			slog.Error("Failed to find user by email", "error", err)
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		// User is Empty ?
		if user == nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		if user.PasswordHash == nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		isValidPassword, err := a.argonService.VerifyPassword(req.Password, *user.PasswordHash)
		if err != nil {
			slog.Error("Failed to verify password", "error", err)
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		if !isValidPassword {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		now := time.Now()
		user.FailedAttempts = 0
		user.LockedUntil = nil
		user.LastLogin = &now

		if err := a.userRepo.Update(ctx, user); err != nil {
			slog.Error("Failed to update user", "error", err)
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		if user.ProfileID == nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		// Get user roles
		roles, err := a.getUserRoles(ctx, *user.ProfileID)
		if err != nil {
			slog.Error("Failed to get user roles", "error", err)
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		// generate tokens
		accessToken, _, err = a.jwtService.GenerateAccessToken(user.UserID, *user.ProfileID, roles)
		if err != nil {
			slog.Error("Failed to generate access token", "error", err)
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		refreshToken, _, err = a.jwtService.GenerateRefreshToken(*user.ProfileID)
		if err != nil {
			slog.Error("Failed to generate refresh token", "error", err)
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		return nil
	}); err != nil {
		return nil, err
	}

	return &model.TokenResponse{
		AccessToken:  accessToken,
		RefreshToken: refreshToken,
	}, nil
}

func (a *AuthUsecaseImpl) GoogleLogin(ctx context.Context, req *model.GoogleLoginRequest) (*model.TokenResponse, error) {
	var (
		accessToken  string
		refreshToken string
	)

	if err := a.txManager.Do(ctx, func(ctx context.Context) error {
		// Verify and get user info from Google ID token
		slog.Info("Verifying Google ID token", "id_token", req.IDToken)
		googleUserInfo, err := a.googleService.VerifyIDToken(ctx, req.IDToken)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgGoogleIDTokenVerifyFailed)
		}

		// Validate email is verified
		if !googleUserInfo.VerifiedEmail {
			return exceptions.NewBadRequestError(constants.MsgGoogleEmailNotVerified)
		}

		// Find or create user
		user, err := a.userRepo.FindByEmail(ctx, googleUserInfo.Email)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		// Create user and profile if not exists
		if user == nil {
			// Check if profile with this email already exists
			existingProfile, err := a.profileRepo.FindByEmail(ctx, googleUserInfo.Email)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalError)
			}

			var profileID uuid.UUID

			if existingProfile != nil {
				// Use existing profile
				profileID = existingProfile.ProfileID
				// Update profile info from Google
				if googleUserInfo.GivenName != nil {
					existingProfile.FirstName = *googleUserInfo.GivenName
				}
				if googleUserInfo.FamilyName != nil {
					existingProfile.LastName = *googleUserInfo.FamilyName
				}
				if googleUserInfo.Picture != "" {
					existingProfile.ProfileImageURL = googleUserInfo.Picture
				}
				// Update existing profile
				if err := a.profileRepo.Update(ctx, existingProfile); err != nil {
					return exceptions.NewInternalServerError(constants.MsgInternalError)
				}

				// Create user with existing profile (PasswordHash is nil for Google OAuth users)
				// Don't set Profile field to avoid trying to create existing profile
				user = &entity.User{
					UserID:       uuid.New(),
					Email:        &googleUserInfo.Email,
					PasswordHash: nil,
					ProfileID:    &profileID,
				}

				if err := a.userRepo.CreateUser(ctx, user); err != nil {
					return exceptions.NewInternalServerError(constants.MsgInternalError)
				}
			} else {
				// Create new profile
				profileID = uuid.New()
				var firstName, lastName string
				if googleUserInfo.GivenName != nil {
					firstName = *googleUserInfo.GivenName
				}
				if googleUserInfo.FamilyName != nil {
					lastName = *googleUserInfo.FamilyName
				}
				profile := &entity.Profile{
					ProfileID:       profileID,
					Email:           googleUserInfo.Email,
					FirstName:       firstName,
					LastName:        lastName,
					ProfileImageURL: googleUserInfo.Picture,
					PhoneNumber:     "0666666666",
				}

				// Create user with new profile (PasswordHash is nil for Google OAuth users)
				user = &entity.User{
					UserID:       uuid.New(),
					Email:        &googleUserInfo.Email,
					PasswordHash: nil,
					ProfileID:    &profileID,
					Profile:      profile,
				}

				if err := a.userRepo.CreateUser(ctx, user); err != nil {
					return exceptions.NewInternalServerError(constants.MsgInternalError)
				}
			}
		} else {
			// Update profile image if available
			if user.Profile != nil && googleUserInfo.Picture != "" {
				user.Profile.ProfileImageURL = googleUserInfo.Picture
				if err := a.userRepo.Update(ctx, user); err != nil {
					return exceptions.NewInternalServerError(constants.MsgInternalError)
				}
			}
		}

		// Update user after successful login
		now := time.Now()
		user.FailedAttempts = 0
		user.LockedUntil = nil
		user.LastLogin = &now

		if err := a.userRepo.Update(ctx, user); err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		// Get profileID for token generation
		var profileID uuid.UUID
		if user.ProfileID != nil {
			profileID = *user.ProfileID
		} else {
			profileID = user.UserID // Fallback to UserID if ProfileID is nil
		}

		// Get user roles
		roles, err := a.getUserRoles(ctx, profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		// Generate tokens
		accessToken, _, err = a.jwtService.GenerateAccessToken(user.UserID, profileID, roles)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		refreshToken, _, err = a.jwtService.GenerateRefreshToken(profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		return nil
	}); err != nil {
		return nil, err
	}

	return &model.TokenResponse{
		AccessToken:  accessToken,
		RefreshToken: refreshToken,
	}, nil
}

// Generate new RefreshToken implements usecase.AuthUsecase.
func (a *AuthUsecaseImpl) RefreshToken(ctx context.Context) (*model.TokenResponse, error) {
	// Get ProfileID from context (set by sessionMiddleware.ValidateSession)
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, err
	}

	profile, err := a.profileRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	if profile == nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	if profile.User == nil || !profile.User.Active {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	// Get user roles
	roles, err := a.getUserRoles(ctx, profileID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	accessToken, _, err := a.jwtService.GenerateAccessToken(profile.User.UserID, profileID, roles)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	refreshToken, _, err := a.jwtService.GenerateRefreshToken(profileID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	return &model.TokenResponse{
		AccessToken:  accessToken,
		RefreshToken: refreshToken,
	}, nil

}

// Register implements usecase.AuthUsecase.
func (a *AuthUsecaseImpl) Register(ctx context.Context, req *model.RegisterRequest) error {
	// Is email already exist
	if err := a.txManager.Do(ctx, func(ctx context.Context) error {
		user, err := a.userRepo.FindByEmail(ctx, req.Email)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		// User is not empty ?
		if user != nil {
			return exceptions.NewBadRequestError(constants.MsgBadRequest)
		}

		hashedPassword, err := a.argonService.HashPassword(req.Password)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		profile, err := a.profileRepo.FindByEmail(ctx, req.Email)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		var profileID uuid.UUID
		var objectKey string
		var oldImageURL string

		if profile != nil {
			// Use existing profile ID
			profileID = profile.ProfileID
			oldImageURL = profile.ProfileImageURL

			// Delete old image if exists
			if oldImageURL != "" && req.ProfileImage != nil {
				if err := a.minioClient.DeleteFile(ctx, oldImageURL); err != nil {
					slog.Error("Failed to delete old profile image", "error", err)
					// Continue even if delete fails, as we'll overwrite with new image
				}
			}

			// Update profile fields
			profile.FirstName = req.FirstName
			profile.LastName = req.LastName
			profile.DOB = &req.DOB
			profile.PhoneNumber = req.PhoneNumber
			profile.Gender = &req.Gender
		} else {
			// Create new profile ID
			profileID = uuid.New()
		}

		// Upload new image if provided
		if req.ProfileImage != nil {
			objectKey = utils.GenerateObjectKey(constants.ProfileImagePath, profileID.String(), req.ProfileImage.FileName)
			_, err = a.minioClient.UploadFile(ctx, objectKey, req.ProfileImage.FileData, req.ProfileImage.ContentType)
			if err != nil {
				slog.Error("Failed to upload profile image", "error", err)
			}
		}

		if profile != nil {
			// Update existing profile
			if objectKey != "" {
				profile.ProfileImageURL = objectKey
			}
			if err := a.profileRepo.Update(ctx, profile); err != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalError)
			}
		} else {
			// Create new profile
			var gender *types.GenderType
			if req.Gender != "" {
				gender = &req.Gender
			}
			profile = &entity.Profile{
				ProfileID:       profileID,
				Email:           req.Email,
				FirstName:       req.FirstName,
				LastName:        req.LastName,
				DOB:             &req.DOB,
				Gender:          gender,
				ProfileImageURL: objectKey,
				PhoneNumber:     req.PhoneNumber,
			}
			if err := a.profileRepo.Create(ctx, profile); err != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalError)
			}
		}

		user = &entity.User{
			UserID:       uuid.New(),
			Email:        &req.Email,
			PasswordHash: &hashedPassword,
			ProfileID:    &profile.ProfileID,
		}

		err = a.userRepo.CreateUser(ctx, user)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		return nil
	}); err != nil {
		return err
	}
	return nil
}

// GetProfileRoles implements usecase.AuthUsecase.
func (a *AuthUsecaseImpl) GetProfileRoles(ctx context.Context, profileID uuid.UUID) ([]string, error) {
	return a.getUserRoles(ctx, profileID)
}

// ValidateRefreshToken implements usecase.AuthUsecase.
func (a *AuthUsecaseImpl) ValidateRefreshToken(ctx context.Context, refreshToken string) (*model.JWTRefreshClaims, error) {
	claims, err := a.jwtService.ValidateRefreshToken(refreshToken)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	return claims, nil
}

// getUserRoles checks user roles by querying Admin, Store, Rider, and User entities
func (a *AuthUsecaseImpl) getUserRoles(ctx context.Context, profileID uuid.UUID) ([]string, error) {
	var roles []string

	// Check if user has Admin role
	admin, err := a.adminRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return nil, err
	}
	if admin != nil {
		roles = append(roles, constants.RoleAdmin)
	}

	// Check if user has Store role
	store, err := a.storeRepo.FindStoreByProfileID(ctx, profileID)
	if err != nil {
		return nil, err
	}
	if store != nil {
		roles = append(roles, constants.RoleStore)
	}

	// Check if user has Rider role
	rider, err := a.riderRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return nil, err
	}
	if rider != nil {
		roles = append(roles, constants.RoleRider)
	}

	// User role is always present if profile exists
	roles = append(roles, constants.RoleUser)

	return roles, nil
}
