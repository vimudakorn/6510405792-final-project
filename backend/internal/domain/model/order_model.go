package model

import (
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type OrderCreateRequest struct {
	CartID int64 `json:"-"` // from path parameter
}

// type OrderItemCreateRequest struct {
// 	MenuID   int64 `json:"menu_id" validate:"required"`
// 	Quantity int64 `json:"quantity" validate:"required"`

// 	// SnapshotMenuName      string  `json:"snapshot_menu_name" validate:"required"`
// 	// SnapshotMenuPrice     float64 `json:"snapshot_menu_price" validate:"required"`
// 	SnapshotMenuAttrValue *string `json:"snapshot_menu_attr_value"`

// 	// PriceAtPurchase   float64 `json:"price_at_purchase" validate:"required"`
// 	AdditionalRequest *string `json:"addtional_request"`
// }

// OrderUpdateStatusRequest is the body for PATCH /v1/order/:order_id/status.
//
// For any status other than canceled, send only "status". behavior_event_code, comment, and type
// must be omitted (server returns 400 if present). Other transitions follow the existing role/state policy only.
//
// When status is canceled:
//   - Optional behavior_event_code (with optional comment): allowlisted codes for rider/store; do not send type.
//   - Without behavior_event_code: customer-only on the order may omit type (no self-penalty). Store or rider
//     participants must send type as "store" or "rider" matching the caller for self-penalty (-5).
//   - comment: optional with behavior_event_code; or with type store|rider (no code) for self-penalty with note.
//     Otherwise omit comment.
type OrderUpdateStatusRequest struct {
	OrderID int64                 `json:"-"`
	Status  types.OrderStatusType `json:"status" validate:"required"`
	// Only when Status is canceled. Omit for all other statuses.
	BehaviorEventCode string `json:"behavior_event_code,omitempty"`
	// Only when Status is canceled: with BehaviorEventCode, or with Type store|rider (self-penalty without code).
	Comment *string `json:"comment,omitempty"`
	// Only when Status is canceled and BehaviorEventCode is omitted. Omit when using BehaviorEventCode.
	// For store/rider cancel without code: required, value "store" or "rider". Customer-only cancel: must be omitted.
	Type string `json:"type,omitempty"`
}

// OrderBehaviorReportRequest is used for POST /order/:order_id/behavior-report (customer only; allowlisted code).
type OrderBehaviorReportRequest struct {
	OrderID           int64   `json:"-"`
	BehaviorEventCode string  `json:"behavior_event_code" validate:"required"`
	Comment           *string `json:"comment,omitempty"`
}

// OrderBehaviorEventResponse is a single behavior score event row for an order (GET list).
type OrderBehaviorEventResponse struct {
	BehaviorScoreEventID int64     `json:"behavior_score_event_id"`
	EventCode            string    `json:"event_code"`
	EventTitle           string    `json:"event_title"`
	EventDescription     string    `json:"event_description"`
	ScoreDelta           int64     `json:"score_delta"`
	Comment              *string   `json:"comment,omitempty"`
	CreatedAt            time.Time `json:"created_at"`
}

// OrderBehaviorOptionResponse is one selectable behavior code for cancel or report (GET catalog).
type OrderBehaviorOptionResponse struct {
	Code                  string `json:"code"`
	Title                 string `json:"title"`
	Description           string `json:"description,omitempty"`
	ActorRole             string `json:"actor_role"`
	TargetRole            string `json:"target_role"`
	RequiresAssignedRider bool   `json:"requires_assigned_rider,omitempty"`
}

// RiderLocationUpdateRequest is used for PATCH /order/:order_id/rider-location
type RiderLocationUpdateRequest struct {
	Latitude  float64 `json:"latitude" validate:"required"`
	Longitude float64 `json:"longitude" validate:"required"`
}

type FindOrderHistoryPaginationRequest struct {
	base.UniversalPaginationRequest
	// HistoryViewType: query "type" — empty = customer orders for JWT profile; admin | rider | store (see usecase).
	HistoryViewType string `query:"type"`
	IncludeDetail   bool   // if true, response includes StoreInfo, CustomerInfo, RiderInfo (default false)
}

type FindOrderHistoryPaginationResponse struct {
	OrderHistories []OrderHistoryResponse `json:"order_histories"`
	Pagination     interface{}            `json:"pagination"`
}

type OrderHistoryResponse struct {
	OrderID        int64                 `json:"order_id"`
	OrderedAt      string                `json:"ordered_at"`
	StoreName      string                `json:"store_name"`
	OrderType      types.TransportType   `json:"order_type"`
	TotalPrice     float64               `json:"total_price"`
	Status         types.OrderStatusType `json:"status"`
	TransportPrice float64               `json:"transport_price"`
	// if transport type == pick up -> show name of customer name
	ShippingInfo string                `json:"shipping_info"`
	StoreInfo    *StoreInfoResponse    `json:"store_info,omitempty"`
	CustomerInfo *CustomerInfoResponse `json:"customer_info,omitempty"`
	RiderInfo    *RiderInfoResponse    `json:"rider_info,omitempty"`
}

type OrderHistoryDetailReponse struct {
	OrderID           int64                 `json:"order_id"`
	OrderedAt         string                `json:"ordered_at"`
	CustomerInfo      CustomerInfoResponse  `json:"customer_info"`
	StoreInfo         StoreInfoResponse     `json:"store_info"`
	RiderInfo         *RiderInfoResponse    `json:"rider_info"`
	Status            types.OrderStatusType `json:"status"`
	PaymentType       types.PaymentType     `json:"payment_type"`
	Items             []OrderItemResponse   `json:"items"`
	TransportPrice    float64               `json:"transport_price"`
	OrderType         types.TransportType   `json:"order_type"`
	SnapshotLatitude  *float64              `json:"snapshot_latitude"`
	SnapshotLongitude *float64              `json:"snapshot_longitude"`
	// Rider position from in-memory tracking (nullable; cleared on order complete/cancel)
	RiderLatitude   *float64 `json:"rider_latitude,omitempty"`
	RiderLongitude  *float64 `json:"rider_longitude,omitempty"`
	IsStoreReviewed *bool    `json:"is_store_reviewed"`
	IsRiderReviewed *bool    `json:"is_rider_reviewed"`
}

type CustomerInfoResponse struct {
	CustomerID          uuid.UUID `json:"customer_id"`
	CustomerFullName    string    `json:"customer_fullname"`
	CustomerPhoneNumber string    `json:"customer_phone_number"`
	ShippingAddress     *string   `json:"shipping_address"`
	ShippingAddressName string    `json:"shipping_address_name"`
	ShippingAddressNote *string   `json:"shipping_address_note"`
}

type StoreInfoResponse struct {
	StoreID     int64  `json:"store_id"`
	StoreName   string `json:"store_name"`
	PhoneNumber string `json:"phone_number"`
	Address     string `json:"address"`
}

type RiderInfoResponse struct {
	RiderID          int64     `json:"rider_id"`
	RiderProfileID   uuid.UUID `json:"rider_profile_id"`
	RiderFullName    string    `json:"rider_fullname"`
	RiderPhoneNumber string    `json:"rider_phone_number"`
	RiderImageURL    *string   `json:"rider_image_url"`
	Rating           *float64  `json:"rating"`
}

type OrderItemResponse struct {
	OrderItemID           int64   `json:"order_item_id"`
	MenuID                int64   `json:"menu_id"`
	Quantity              int64   `json:"quantity"`
	SnapshotMenuName      string  `json:"snapshot_menu_name"`
	SnapshotMenuPrice     float64 `json:"snapshot_menu_price"`
	SnapshotMenuAttrValue *string `json:"snapshot_menu_attr_value"`

	PriceAtPurchase   float64 `json:"price_at_purchase"`
	AdditionalRequest *string `json:"addtional_request"`
}

type OrderStatusResponse struct {
	OrderID      int64                 `json:"order_id"`
	Status       types.OrderStatusType `json:"status"`
	StoreInfo    StoreInfoResponse     `json:"store_info"`
	RiderInfo    *RiderInfoResponse    `json:"rider_info"`
	CustomerInfo CustomerInfoResponse  `json:"customer_info"`
}

// JobOfferExpiry is the expiry info for a job offer sent to riders.
type JobOfferExpiry struct {
	ExpiresAtUnix    int64 `json:"expires_at_unix"`
	ExpiresInSeconds int   `json:"expires_in_seconds"`
}

// OrderHistoryWithJobOfferResponse is OrderHistoryResponse plus job_offer expiry (for WebSocket event job_offer).
type OrderHistoryWithJobOfferResponse struct {
	OrderHistoryResponse
	JobOffer JobOfferExpiry `json:"job_offer"`
}
