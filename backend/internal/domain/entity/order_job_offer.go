package entity

import (
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

// JobOfferStatus represents the state of a job offer
type JobOfferStatus string

const (
	JobOfferStatusPending JobOfferStatus = "pending"
	JobOfferStatusExpired JobOfferStatus = "expired"
)

// OrderJobOffer records that an order was offered to a rider; used for penalization and excluded list
type OrderJobOffer struct {
	database.BaseEntity
	OrderJobOfferID int64          `gorm:"primaryKey;autoIncrement"`
	OrderID         int64          `gorm:"not null;index"`
	RiderID         int64          `gorm:"not null;index"`
	OfferedAt       time.Time      `gorm:"not null"`
	ExpiresAt       time.Time      `gorm:"not null;index"`
	Status          JobOfferStatus `gorm:"type:varchar(20);not null;default:'pending'"`
	Order           *Order         `gorm:"foreignKey:OrderID;references:OrderID"`
	Rider           *Rider         `gorm:"foreignKey:RiderID;references:RiderID"`
}
