package model

import (
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base"
)

type NotificationItemResponse struct {
	NotificationID string                 `json:"notification_id"`
	Title          string                 `json:"title"`
	Body           string                 `json:"body"`
	Type           string                 `json:"type"`
	Role           string                 `json:"role"`
	IsRead         bool                   `json:"is_read"`
	CreatedAt      string                 `json:"created_at"`
	Route          string                 `json:"route,omitempty"`
	Params         map[string]string      `json:"params,omitempty"`
	Query          map[string]string      `json:"query,omitempty"`
	Data           map[string]interface{} `json:"data,omitempty"`
}

type NotificationCountResponse struct {
	Unread int64 `json:"unread"`
}

type OverallNotificationResponse struct {
	UserNotification  NotificationCountResponse `json:"user_notification"`
	StoreNotification NotificationCountResponse `json:"store_notification"`
	RiderNotification NotificationCountResponse `json:"rider_notification"`
	AdminNotification NotificationCountResponse `json:"admin_notification"`
	TotalUnread       int64                     `json:"total_unread"`
}

// FindNotificationPaginationRequest for pagination support
type FindNotificationPaginationRequest struct {
	base.UniversalPaginationRequest
	Role *string `json:"role,omitempty"` // Optional role filter
}

// FindNotificationPaginationResponse with pagination metadata
type FindNotificationPaginationResponse struct {
	Notifications []NotificationItemResponse `json:"notifications"`
	Unread        int64                      `json:"unread"`
	Pagination    interface{}                `json:"pagination"`
}

// For creating notifications from domain events
type NotificationCreateInput struct {
	ProfileID uuid.UUID
	Role      string
	Type      string
	Title     string
	Body      string
	Route     string
	Params    map[string]string
	Query     map[string]string
	Data      map[string]interface{}
}
