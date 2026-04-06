package entity

import (
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type Address struct {
	database.BaseEntity
	AddressID int64     `gorm:"primaryKey;autoIncrement"`
	ProfileID uuid.UUID `gorm:"type:uuid;index"`

	// Contact information
	ContactName        string `gorm:"not null"`
	ContactPhoneNumber string `gorm:"not null"`

	// Address name
	AddressName string `gorm:"not null"`

	// For displaying physical address
	AddressLine1 string `gorm:"not null"`
	AddressLine2 *string
	SubDistrict  string `gorm:"not null"`
	District     string `gorm:"not null"`
	Province     string `gorm:"not null"`
	ZipCode      string `gorm:"not null"`

	// Location coordinates
	Latitude  float64 `gorm:"type:double precision"`
	Longitude float64 `gorm:"type:double precision"`

	// Tag e.g. home / work
	Label *types.AddressLabelType `gorm:"type:varchar(20)"`

	// User-edit note
	Note *string

	// // Is default delivery location?
	// IsDefault bool `gorm:"default:false"`
}
