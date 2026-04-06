package model

import (
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type ProfileInfoResponse struct {
	FirstName       string            `json:"first_name"`
	LastName        string            `json:"last_name"`
	FullName        string            `json:"full_name"`
	Email           string            `json:"email"`
	ProfileImageURL string            `json:"profile_image_url"`
	DOB             *time.Time        `json:"dob"`
	Gender          *types.GenderType `json:"gender"`
	PhoneNumber     string            `json:"phone_number"`
	BehaviorScore   int64             `json:"behavior_score"`
}

type UpdateProfileRequest struct {
	FirstName   string            `json:"first_name" validate:"omitempty"`
	LastName    string            `json:"last_name" validate:"omitempty"`
	DOB         *time.Time        `json:"dob" validate:"omitempty"`
	Gender      *types.GenderType `json:"gender" validate:"omitempty,gender"`
	PhoneNumber string            `json:"phone_number" validate:"omitempty"`
}

type UpdateProfileImageRequest struct {
	ProfileImage *FormFileData
}
