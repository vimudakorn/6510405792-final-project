package entity

import (
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

// Notification represents a notification delivered to a specific profile/role.
type Notification struct {
	database.BaseEntity
	NotificationID int64     `gorm:"primaryKey;autoIncrement"`
	ProfileID      uuid.UUID `gorm:"type:uuid;index"` // receiver
	Role           string    `gorm:"size:32;index"`   // user|store|rider|admin
	Type           string    `gorm:"size:64;index"`   // e.g. order_status, registration_store, registration_rider, verify_store, verify_rider
	Title          string    `gorm:"size:255"`
	Body           string    `gorm:"type:text"`
	Route          string    `gorm:"size:255"`   // client route for navigation
	Params         []byte    `gorm:"type:jsonb"` // params for route
	Query          []byte    `gorm:"type:jsonb"` // query params
	Data           []byte    `gorm:"type:jsonb"` // extra payload (e.g. order_id, status)
	IsRead         bool      `gorm:"default:false;index"`
}
