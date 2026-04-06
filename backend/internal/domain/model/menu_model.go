package model

import (
	"time"
)

// get detail of create menu with json but upload menuImage with formData
// MenuRecommendationRequest is the request for menu recommendation (lat/long only; K and radius from config/usecase).
type MenuRecommendationRequest struct {
	Latitude  float64 `query:"latitude" json:"latitude" validate:"required,min=-90,max=90"`
	Longitude float64 `query:"longitude" json:"longitude" validate:"required,min=-180,max=180"`
}

// get detail of create menu with json but upload menuImage with formData
type MenuCreateRequest struct {
	Topic string `json:"topic"`

	FoodCategoryID int64 `json:"food_category_id"`

	IsSale      *bool   `json:"is_sale" validate:"required"`
	Name        string  `json:"name" validate:"required"`
	Description *string `json:"description"`

	Price    float64 `json:"price" validate:"required"`
	Discount float64 `json:"discount"`

	Stock *int64 `json:"stock"`
	// Optional promo window: omit both, or send both; start must be before end.
	StartDiscount *time.Time `json:"start_discount"`
	EndDiscount   *time.Time `json:"end_discount"`

	Attributes []AttributeCreateRequest `json:"attributes"`
}

// use form data instead of json
type MenuImageUpdateRequest struct {
	MenuID    int64 `validate:"required"`
	MenuImage *FormFileData
}

type MenuUpdateRequest struct {
	MenuID         int64                    `json:"menu_id" validate:"required"`
	Topic          string                   `json:"topic" validate:"required"`
	FoodCategoryID int64                    `json:"food_category_id"`
	IsSale         *bool                    `json:"is_sale" validate:"required"`
	Name           string                   `json:"name" validate:"required"`
	Description    *string                  `json:"description"`
	Price          float64                  `json:"price" validate:"required"`
	Discount       float64                  `json:"discount"`
	Stock          *int64                   `json:"stock"`
	// Optional promo window: omit both, or send both; start must be before end.
	StartDiscount  *time.Time               `json:"start_discount"`
	EndDiscount    *time.Time               `json:"end_discount"`
	Attributes     []AttributeUpdateRequest `json:"attributes"`
}

type TotalMenuResponse struct {
	MenuID int64 `json:"menu_id"`

	ImagePath string `json:"image_path"`
	Topic     string `json:"topic"`

	FoodCategory FoodCategoryResponse `json:"food_category"`

	IsSale               bool       `json:"is_sale"`
	Name                 string     `json:"name"`
	Description          *string    `json:"description"`
	Price                float64    `json:"price"`
	Discount             float64    `json:"discount"`
	SalePrice            float64    `json:"sale_price"`
	Stock                *int64     `json:"stock"`
	StartDiscount        *time.Time `json:"start_discount"`
	EndDiscount          *time.Time `json:"end_discount"`
	TotalOrderedQuantity int64      `json:"total_ordered_quantity"`
}

type MenuDetailResponse struct {
	MenuID   int64 `json:"menu_id"`
	StoreID  int64 `json:"store_id"`

	ImagePath string `json:"image_path"`
	Topic     string `json:"topic"`

	FoodCategory FoodCategoryResponse `json:"food_category"`

	IsSale               bool       `json:"is_sale"`
	Name                 string     `json:"name"`
	Description          *string    `json:"description"`
	Price                float64    `json:"price"`
	Discount             float64    `json:"discount"`
	SalePrice            float64    `json:"sale_price"`
	Stock                *int64     `json:"stock"`
	StartDiscount        *time.Time `json:"start_discount"`
	EndDiscount          *time.Time `json:"end_discount"`
	TotalOrderedQuantity int64      `json:"total_ordered_quantity"`

	Attributes []AttributeResponse `json:"attributes"`
}

type FoodCategoryResponse struct {
	FoodCategoryID          int64   `json:"food_category_id"`
	FoodCategoryName        string  `json:"food_category_name"`
	FoodCategoryDescription *string `json:"food_category_description"`
}

type AttributeResponse struct {
	AttributeID   int64  `json:"attribute_id"`
	Topic         string `json:"topic"`
	IsRequired    bool   `json:"is_required"`
	IsMultiple    bool   `json:"is_multiple"`
	SelectedCount int64  `json:"selected_count"`
	TotalCount    int64  `json:"total_count"`

	AttributeValutes []AttributeValueResponse `json:"attribute_values"`
}

type AttributeValueResponse struct {
	AttributeValuteID int64   `json:"attribute_value_id"`
	Topic             string  `json:"topic"`
	Price             float64 `json:"price"`
}
