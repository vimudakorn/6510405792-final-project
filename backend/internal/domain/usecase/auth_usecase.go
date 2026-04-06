package usecase

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type AuthUsecase interface {
	Login(ctx context.Context, req *model.LoginRequest) (*model.TokenResponse, error)
	GoogleLogin(ctx context.Context, req *model.GoogleLoginRequest) (*model.TokenResponse, error)
	RefreshToken(ctx context.Context) (*model.TokenResponse, error)
	Register(ctx context.Context, req *model.RegisterRequest) error
	ValidateRefreshToken(ctx context.Context, refreshToken string) (*model.JWTRefreshClaims, error)
	GetProfileRoles(ctx context.Context, profileID uuid.UUID) ([]string, error)
}
