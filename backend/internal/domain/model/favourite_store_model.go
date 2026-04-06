package model

import (
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type FindFavouriteStorePaginationRequest struct {
	base.UniversalPaginationRequest
	Latitude  *float64 `query:"latitude" json:"latitude,omitempty" validate:"omitempty,min=-90,max=90"`
	Longitude *float64 `query:"longitude" json:"longitude,omitempty" validate:"omitempty,min=-180,max=180"`
}

type FindFavouriteStorePaginationResponse struct {
	FavouriteStores []FavouriteStoreResponse `json:"favourite_stores"`
	Pagination      interface{}              `json:"pagination"`
}

type FavouriteStoreResponse struct {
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
	Distance        *float64                  `json:"distance,omitempty"`
	DeliveryPrice   *float64                  `json:"delivery_price,omitempty"`
}

type FavouriteStoreCreateRequest struct {
	StoreID int64 `json:"store_id" validate:"required"`
}

type FavouriteStoreListItem struct {
	StoreID   int64  `json:"store_id"`
	StoreName string `json:"store_name"`
}
