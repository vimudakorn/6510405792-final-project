package entity

import (
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

type Rider struct {
	database.BaseEntity
	RiderID   int64     `gorm:"primaryKey;autoIncrement"`
	ProfileID uuid.UUID `gorm:"type:uuid;uniqueIndex"`

	FirstName       string  `gorm:"type:varchar(100)"`
	LastName        string  `gorm:"type:varchar(100)"`
	StudentID       string  `gorm:"type:varchar(20);uniqueIndex"`
	Faculty         string  `gorm:"type:varchar(100)"`
	Department      string  `gorm:"type:varchar(100)"`
	ProfileImageURL *string `gorm:"type:varchar(255)"`

	StudentCardImagePath string `gorm:""` // deprecated: use Documents relation

	Profile   *Profile        `gorm:"foreignKey:ProfileID;references:ProfileID"`
	Documents []RiderDocument `gorm:"foreignKey:RiderID;references:RiderID"`
	Rating    *float64
	IsVerify  bool `gorm:"default=false"`

	BehaviorScore       int64      `gorm:"not null;default:100"` // behavior score aggregate (rider), max 100
	BannedUntil         *time.Time `gorm:"index"`                // when non-nil and > now, rider is banned
	BanOccurrenceIndex  int        `gorm:"not null;default:0"`   // 1-9; 0 = never banned
}

// GetFullName returns the rider's full name from FirstName and LastName.
func (r *Rider) GetFullName() string {
	return strings.TrimSpace(r.FirstName + " " + r.LastName)
}
