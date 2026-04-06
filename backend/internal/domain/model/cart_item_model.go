package model

import (
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type CartItemCreateRequest struct {
	MenuID            int64                                 `json:"menu_id" validate:"required"`
	Quantity          int64                                 `json:"quantity" validate:"required"`
	AttributeValues   []CartItemAttributeValueCreateRequest `json:"attribute_values"`
	AdditionalRequest *string                               `json:"additional_request"`
	OrderType         types.TransportType                   `json:"order_type" validate:"required,transport_type"`
	PaymentType       types.PaymentType                     `json:"payment_type" validate:"required,payment_type"`
	// Address snapshot fields (required)
	ContactName        string  `json:"contact_name" validate:"required"`
	ContactPhoneNumber string  `json:"contact_phone_number" validate:"required"`
	AddressName        string  `json:"address_name" validate:"required"`
	AddressLine1       string  `json:"address_line_1" validate:"required"`
	AddressLine2       *string `json:"address_line_2"`
	SubDistrict        string  `json:"sub_district" validate:"required"`
	District           string  `json:"district" validate:"required"`
	Province           string  `json:"province" validate:"required"`
	ZipCode            string  `json:"zip_code" validate:"required"`
	Latitude           float64 `json:"latitude" validate:"required"`
	Longitude          float64 `json:"longitude" validate:"required"`
	Note               *string `json:"note"`
}

type CartItemAttributeValueCreateRequest struct {
	AttributeID      int64 `json:"attribute_id" validate:"required"`
	AttributeValueID int64 `json:"attribute_value_id" validate:"required"`
}

type CartItemUpsertRequest struct {
	CartItemID      *int64                         `json:"cart_item_id,omitempty"` // optional for create, required for update
	MenuID          int64                          `json:"menu_id" validate:"required"`
	Quantity        int64                          `json:"quantity" validate:"required"`
	AttributeValues []CartItemAttributeValueUpsert `json:"attribute_values"`
}

type CartItemAttributeValueUpsert struct {
	AttributeValueID int64 `json:"attribute_value_id" validate:"required"`
}

type CartUpdateRequest struct {
	OrderType          *types.TransportType `json:"order_type" validate:"omitempty,transport_type"`
	PaymentType        *types.PaymentType   `json:"payment_type" validate:"omitempty,payment_type"`
	ContactName        *string              `json:"contact_name" validate:"omitempty"`
	ContactPhoneNumber *string              `json:"contact_phone_number" validate:"omitempty"`
	AddressName        *string              `json:"address_name" validate:"omitempty"`
	AddressLine1       *string              `json:"address_line_1" validate:"omitempty"`
	AddressLine2       *string              `json:"address_line_2"`
	SubDistrict        *string              `json:"sub_district" validate:"omitempty"`
	District           *string              `json:"district" validate:"omitempty"`
	Province           *string              `json:"province" validate:"omitempty"`
	ZipCode            *string              `json:"zip_code" validate:"omitempty"`
	Latitude           *float64             `json:"latitude" validate:"omitempty"`
	Longitude          *float64             `json:"longitude" validate:"omitempty"`
	Note               *string              `json:"note"`
}

type CartItemUpdateRequest struct {
	Quantity          int64                          `json:"quantity" validate:"required"`
	AttributeValues   []CartItemAttributeValueUpsert `json:"attribute_values"`
	AdditionalRequest *string                        `json:"additional_request"`
}

type CartResponse struct {
	CartID         int64               `json:"cart_id" validate:"required"`
	StoreID        int64               `json:"store_id" validate:"required"`
	StoreName      string              `json:"store_name" validate:"required"`
	StoreType      types.StoreType     `json:"store_type" validate:"required"`
	StoreImageUrl  string              `json:"store_image_url" validate:"required"`
	StoreLatitude  float64             `json:"store_latitude" validate:"required"`
	StoreLongitude float64             `json:"store_longitude" validate:"required"`
	StoreAddress   string              `json:"store_address" validate:"required"`
	OrderType      types.TransportType `json:"order_type" validate:"required"`
	PaymentType    types.PaymentType   `json:"payment_type"`
	IsOpen         bool                `json:"is_open" validate:"required"`

	TransportPrice float64 `json:"transport_price"`

	CartItems []CartItemResponse `json:"cart_items"`
	// Address snapshot fields
	SnapshotContactName        string  `json:"snapshot_contact_name" validate:"required"`
	SnapshotContactPhoneNumber string  `json:"snapshot_contact_phone_number" validate:"required"`
	SnapshotAddressName        string  `json:"snapshot_address_name" validate:"required"`
	SnapshotAddressLine1       string  `json:"snapshot_address_line_1" validate:"required"`
	SnapshotAddressLine2       *string `json:"snapshot_address_line_2"`
	SnapshotSubDistrict        string  `json:"snapshot_sub_district" validate:"required"`
	SnapshotDistrict           string  `json:"snapshot_district" validate:"required"`
	SnapshotProvince           string  `json:"snapshot_province" validate:"required"`
	SnapshotZipCode            string  `json:"snapshot_zip_code" validate:"required"`
	SnapshotLatitude           float64 `json:"snapshot_latitude" validate:"required"`
	SnapshotLongitude          float64 `json:"snapshot_longitude" validate:"required"`
	SnapshotNote               *string `json:"snapshot_note"`
}

type CartItemResponse struct {
	CartItemID              int64                            `json:"cart_item_id" validate:"required"`
	MenuID                  int64                            `json:"menu_id" validate:"required"`
	MenuName                string                           `json:"menu_name" validate:"required"`
	MenuPrice               float64                          `json:"menu_price" validate:"required"`
	Quantity                int64                            `json:"quantity" validate:"required"`
	CartItemAttributeValues []CartItemAttributeValueResponse `json:"cart_item_attribute_values" validate:"required"`
	AdditionalRequest       *string                          `json:"addtional_request" validate:"required"`
}

type CartItemAttributeValueResponse struct {
	CartItemAttributeValueID int64   `json:"cart_item_attribute_value_id" validate:"required"`
	AttributeValueID         int64   `json:"attribute_value_id" validate:"required"`
	AttributeValueTopic      string  `json:"attribute_value_topic" validate:"required"`
	AttributeValuePrice      float64 `json:"attribute_value_price" validate:"required"`
	IsActive                 bool    `json:"is_active" validate:"required"`
}
