package model

import "github.com/google/uuid"

// RiderDetailResponse is the response for GET /rider/info (current user's rider info).
type RiderDetailResponse struct {
	RiderID         int64     `json:"rider_id"`
	ProfileID       uuid.UUID `json:"profile_id"`
	FirstName       string    `json:"first_name"`
	LastName        string    `json:"last_name"`
	RiderFullName   string    `json:"rider_fullname"`
	StudentID       string    `json:"student_id"`
	Faculty         string    `json:"faculty"`
	Department      string    `json:"department"`
	PhoneNumber     string    `json:"phone_number"`
	Rating          *float64  `json:"rating"`
	BehaviorScore   int64     `json:"behavior_score"`
	IsVerify        bool      `json:"is_verify"`
	// ProfileImageURL is the rider entity's profile image (MinIO object key), not profiles.profile_image_url.
	ProfileImageURL *string `json:"profile_image_url"`
	// TodayEarnings is sum of transport_price for completed delivery orders today (calendar day Asia/Bangkok, GMT+7).
	TodayEarnings float64 `json:"today_earnings"`
}

// CreateRiderRequest is used for rider registration with multipart form.
// Form fields: first_name, last_name, student_id, faculty, department.
// File fields: student_card_front (required), student_card_back, national_id_front, national_id_back (optional).
type CreateRiderRequest struct {
	FirstName  string `form:"first_name" json:"first_name" validate:"required"`
	LastName   string `form:"last_name" json:"last_name" validate:"required"`
	StudentID  string `form:"student_id" json:"student_id" validate:"required"`
	Faculty    string `form:"faculty" json:"faculty" validate:"required"`
	Department string `form:"department" json:"department" validate:"required"`

	// Documents: at least student_card_front must be provided (enforced in usecase)
	StudentCardFront *FormFileData `form:"-" json:"-"`
	StudentCardBack  *FormFileData `form:"-" json:"-"`
	NationalIDFront  *FormFileData `form:"-" json:"-"`
	NationalIDBack   *FormFileData `form:"-" json:"-"`
}

// UploadStudentCardRequest is deprecated: use CreateRiderRequest for new flows.
type UploadStudentCardRequest struct {
	StudentCardImage *FormFileData
}

type UpdateRiderProfileImageRequest struct {
	ProfileImage *FormFileData
}
