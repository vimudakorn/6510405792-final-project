package entity

import (
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

type Admin struct {
	database.BaseEntity
	AdminID         int64  `gorm:"primaryKey;autoIncrement"`
	FirstName       string `gorm:"not null"`
	LastName        string `gorm:"not null"`
	ProfileImageURL string
	ProfileID       uuid.UUID `gorm:"type:uuid;uniqueIndex"`

	Profile *Profile `gorm:"foreignKey:ProfileID;references:ProfileID"`
}
