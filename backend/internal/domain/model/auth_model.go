package model

import (
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type LoginRequest struct {
	Email    string `json:"email" validate:"required"`
	Password string `json:"password" validate:"required"`
}

type GoogleLoginRequest struct {
	IDToken string `json:"id_token" validate:"required"`
}

type RegisterRequest struct {
	Email        string           `json:"email" validate:"required"`
	Password     string           `json:"password" validate:"required"`
	FirstName    string           `json:"firstname" validate:"required"`
	LastName     string           `json:"lastname" validate:"required"`
	DOB          time.Time        `json:"dob" validate:"required"`
	Gender       types.GenderType `json:"gender" validate:"required,gender"`
	PhoneNumber  string           `json:"phone_number" validate:"required"`
	ProfileImage *FormFileData
}

type TokenRequest struct {
	RefreshToken string    `json:"-"`
	UserID       uuid.UUID `json:"-"`
	ProfileID    uuid.UUID `json:"-"`
	// TokenID      string    `json:"-"`
}

type TokenResponse struct {
	AccessToken  string `json:"access_token"`
	RefreshToken string `json:"refresh_token"`
}
