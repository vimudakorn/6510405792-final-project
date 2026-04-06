package model

import (
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type StoreCreateRequest struct {
	StoreType        types.StoreType   `json:"store_type" validate:"required,store_type"`
	StoreName        string            `json:"store_name" validate:"required"`
	Address          string            `json:"address" validate:"required"`
	Latitude         float64           `json:"latitude" validate:"required"`
	Longitude        float64           `json:"longitude" validate:"required"`
	PhoneNumber      string            `json:"phone_number" validate:"required"`
	StoreCategoryIDs []int64           `json:"store_category_id"`
	OpenTimes        []OpenTimeRequest `json:"open_times"`
	IsVerify         bool              `json:"is_verify"`
}

// get by formData for upload image
type UpdateStoreImageRequest struct {
	StoreImage *FormFileData
}

type OpenTimeRequest struct {
	DayOfWeek int64      `json:"day_of_week" validate:"required,min=1,max=7"`
	OpenTime  *time.Time `json:"open_time"`
	CloseTime *time.Time `json:"close_time"`
}

type StoreUpdateRequest struct {
	// StoreID          int64             `json:"-" valudate:"required"`
	StoreType        types.StoreType   `json:"store_type" validate:"required,store_type"`
	StoreStatus      types.StoreStatus `json:"store_status" validate:"required,store_status"`
	StoreName        string            `json:"store_name" validate:"required"`
	Address          string            `json:"address" validate:"required"`
	Latitude         float64           `json:"latitude" validate:"required"`
	Longitude        float64           `json:"longitude" validate:"required"`
	PhoneNumber      string            `json:"phone_number" validate:"required"`
	StoreCategoryIDs []int64           `json:"store_category_id"`
	OpenTimes        []OpenTimeRequest `json:"open_times"`
}

// StoreRecommendationRequest is the request for store recommendation (lat/long only; radius is defined in usecase method).
type StoreRecommendationRequest struct {
	Latitude  float64 `query:"latitude" json:"latitude" validate:"required,min=-90,max=90"`
	Longitude float64 `query:"longitude" json:"longitude" validate:"required,min=-180,max=180"`
}

type FindStorePaginationRequest struct {
	base.UniversalPaginationRequest
	// Latitude and Longitude for distance-based sorting (optional). When provided, stores are sorted by distance ASC.
	Latitude  *float64 `query:"latitude" json:"latitude,omitempty" validate:"omitempty,min=-90,max=90"`
	Longitude *float64 `query:"longitude" json:"longitude,omitempty" validate:"omitempty,min=-180,max=180"`
}

type FindStorePaginationResponse struct {
	Stores     []StoreResponse `json:"stores"`
	Pagination interface{}     `json:"pagination"`
}

type StoreResponse struct {
	StoreID         int64                     `json:"store_id"`
	StoreName       string                    `json:"store_name"`
	StoreType       types.StoreType           `json:"store_type"`
	StoreStatus     types.StoreStatus         `json:"store_status"`
	StoreImagePath  string                    `json:"store_image_path"`
	Address         string                    `json:"address"`
	Latitude        float64                   `json:"latitude"`
	Longitude       float64                   `json:"longitude"`
	PhoneNumber     string                    `json:"phone_number"`
	OpenTimes       []OpenTimeResponse        `json:"open_times"`
	StoreCategories []StoreCategoriesResponse `json:"store_category_assignment"`
	Rating          float64                   `json:"rating"`
	ReviewCount     int64                     `json:"review_count"`
	BehaviorScore   int64                     `json:"behavior_score"`
	IsVerify        bool                      `json:"is_verify"`
	// Per-star review counts (only for customer-submitted reviews)
	Star1Count int64 `json:"star_1_count"`
	Star2Count int64 `json:"star_2_count"`
	Star3Count int64 `json:"star_3_count"`
	Star4Count int64 `json:"star_4_count"`
	Star5Count int64 `json:"star_5_count"`
	// Distance in km from user's lat/long when provided; omitempty so it is absent otherwise
	Distance *float64 `json:"distance,omitempty"`
	// DeliveryPrice (THB) calculated from distance when distance is provided; omitempty otherwise
	DeliveryPrice *float64 `json:"delivery_price,omitempty"`
}

type OpenTimeResponse struct {
	DayOfWeek int64      `json:"day_of_week"`
	OpenTime  *time.Time `json:"open_time"`
	CloseTime *time.Time `json:"close_time"`
}

type StoreCategoriesResponse struct {
	StoreCategoryID   int64   `json:"store_category_id"`
	StoreCategoryName string  `json:"store_category_name"`
	StoreCategoryDesc *string `json:"store_category_desc"`
}
