package service

import (
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

// JWTService defines the interface for JWT operations
type JWTService interface {
	// GenerateAccessToken generates a new access token
	GenerateAccessToken(userID uuid.UUID, profileID uuid.UUID, roles []string) (string, *model.JWTAccessClaims, error)

	// GenerateRefreshToken generates a new refresh token
	GenerateRefreshToken(profileID uuid.UUID) (string, *model.JWTRefreshClaims, error)

	// ValidateRefreshToken validates a refresh token
	ValidateRefreshToken(tokenString string) (*model.JWTRefreshClaims, error)

	// ValidateAccessToken validates an access token
	ValidateAccessToken(tokenString string) (*model.JWTAccessClaims, error)

	// GetAccessTokenExpiration returns access token expiration duration
	GetAccessTokenExpiration() time.Duration

	// GetRefreshTokenExpiration returns refresh token expiration duration
	GetRefreshTokenExpiration() time.Duration
}
