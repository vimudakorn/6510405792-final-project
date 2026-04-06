package entity

import (
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

type User struct {
	database.BaseEntity
	UserID uuid.UUID `gorm:"column:user_id;type:uuid;primaryKey;default:gen_random_uuid()"`

	Email        *string `gorm:"uniqueIndex"`
	PasswordHash *string

	OAuthProvider *string
	OAuthSubject  *string
	OAuthEmail    *string

	FailedAttempts     int `gorm:"default:0"`
	LockedUntil        *time.Time
	LastLogin          *time.Time
	LastPasswordChange *time.Time

	ProfileID *uuid.UUID `gorm:"type:uuid;uniqueIndex"`
	Profile   *Profile   `gorm:"foreignKey:ProfileID"`
}
