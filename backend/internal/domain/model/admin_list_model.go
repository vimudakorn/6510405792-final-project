package model

import (
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base"
)

// FindAdminListPaginationRequest is the standard offset pagination wrapper for admin directory endpoints.
type FindAdminListPaginationRequest struct {
	base.UniversalPaginationRequest
}

type AdminDirectoryProfileSummary struct {
	ProfileID       uuid.UUID `json:"profile_id"`
	FirstName       string    `json:"first_name"`
	LastName        string    `json:"last_name"`
	Email           string    `json:"email"`
	PhoneNumber     string    `json:"phone_number"`
	ProfileImageURL string    `json:"profile_image_url"`
}

type AdminDirectoryUser struct {
	UserID    uuid.UUID                     `json:"user_id"`
	Email     *string                       `json:"email,omitempty"`
	Active    bool                          `json:"active"`
	CreatedAt time.Time                     `json:"created_at"`
	Profile   *AdminDirectoryProfileSummary `json:"profile,omitempty"`
}

type AdminUserListResponse struct {
	Users      []AdminDirectoryUser `json:"users"`
	Pagination interface{}          `json:"pagination"`
}

// AdminDirectoryStore extends public store payload with admin-only fields.
type AdminDirectoryStore struct {
	StoreResponse
	Active    bool       `json:"active"`
	DeletedAt *time.Time `json:"deleted_at,omitempty"`
}

type AdminStoreListResponse struct {
	Stores     []AdminDirectoryStore `json:"stores"`
	Pagination interface{}           `json:"pagination"`
}

type AdminDirectoryRider struct {
	RiderID         int64                         `json:"rider_id"`
	ProfileID       uuid.UUID                     `json:"profile_id"`
	FirstName       string                        `json:"first_name"`
	LastName        string                        `json:"last_name"`
	StudentID       string                        `json:"student_id"`
	Faculty         string                        `json:"faculty"`
	Department      string                        `json:"department"`
	IsVerify        bool                          `json:"is_verify"`
	Active          bool                          `json:"active"`
	CreatedAt       time.Time                     `json:"created_at"`
	Rating          *float64                      `json:"rating,omitempty"`
	ProfileImageURL *string                       `json:"profile_image_url,omitempty"`
	Profile         *AdminDirectoryProfileSummary `json:"profile,omitempty"`
}

type AdminRiderListResponse struct {
	Riders     []AdminDirectoryRider `json:"riders"`
	Pagination interface{}           `json:"pagination"`
}

type AdminDirectoryAdminRow struct {
	AdminID   int64                         `json:"admin_id"`
	ProfileID uuid.UUID                     `json:"profile_id"`
	FirstName string                        `json:"first_name"`
	LastName  string                        `json:"last_name"`
	Active    bool                          `json:"active"`
	CreatedAt time.Time                     `json:"created_at"`
	Profile   *AdminDirectoryProfileSummary `json:"profile,omitempty"`
}

type AdminAdminListResponse struct {
	Admins     []AdminDirectoryAdminRow `json:"admins"`
	Pagination interface{}              `json:"pagination"`
}

type UpdateAdminProfileRequest struct {
	FirstName string `json:"first_name" validate:"omitempty"`
	LastName  string `json:"last_name" validate:"omitempty"`
}

type UpdateAdminProfileImageRequest struct {
	ProfileImage *FormFileData
}
