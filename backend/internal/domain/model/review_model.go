package model

import (
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base"
)

type FindStoreReviewPaginationRequest struct {
	base.UniversalPaginationRequest
	StoreID int64 `json:"-"` // set from path in handler
}

type FindStoreReviewPaginationResponse struct {
	StoreReviews []StoreReviewItemResponse `json:"store_reviews"`
	Pagination   interface{}               `json:"pagination"`
}

type StoreReviewItemResponse struct {
	StoreReviewID   int64   `json:"store_review_id"`
	OrderID         int64   `json:"order_id"`
	Stars           int64   `json:"stars"`
	Comment         *string `json:"comment,omitempty"`
	ReviewerName    string  `json:"reviewer_name,omitempty"`
	CreatedAt       string  `json:"created_at,omitempty"`
}

type CreateStoreReviewRequest struct {
	OrderID int64   `json:"-"`
	Stars   int64   `json:"stars" validate:"required,oneof=1 2 3 4 5"` // integer 1-5 only
	Comment *string `json:"comment"`
}

type CreateStoreReviewResponse struct {
	StoreReviewID int64   `json:"store_review_id"`
	StoreID       int64   `json:"store_id"`
	AvgRating     float64 `json:"avg_rating"`
	ReviewCount   int64   `json:"review_count"`
}

type CreateRiderReviewRequest struct {
	OrderID int64   `json:"-"`
	Stars   int64   `json:"stars" validate:"required,oneof=1 2 3 4 5"` // integer 1-5 only
	Comment *string `json:"comment"`
}

type CreateRiderReviewResponse struct {
	RiderReviewID int64   `json:"rider_review_id"`
	RiderID       int64   `json:"rider_id"`
	AvgRating     float64 `json:"avg_rating"`
	ReviewCount   int64   `json:"review_count"`
}
