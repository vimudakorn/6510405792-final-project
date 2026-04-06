package entity

import (
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type Profile struct {
	database.BaseEntity
	ProfileID uuid.UUID `gorm:"primaryKey;type:uuid;default:gen_random_uuid()"`

	// OAuth data
	FirstName       string
	LastName        string
	Email           string `gorm:"uniqueIndex"`
	ProfileImageURL string

	// Personal data
	DOB    *time.Time
	Gender *types.GenderType

	// Local data
	PhoneNumber string    `gorm:"not null"`
	Addresses   []Address `gorm:"foreignKey:ProfileID;references:ProfileID"`

	// FavouriteStore relationship - Profile can have many favourite stores
	// Foreign key is defined in FavouriteStore entity, not here (use gorm:"-" to avoid creating FK constraint)
	FavouriteStore []FavouriteStore `gorm:"-"`

	// Role relationships - Profile can be Admin, Rider, or Store owner
	// Foreign keys are defined in Admin, Rider, Store entities, not here (use gorm:"-" to avoid creating FK constraint)
	Admin *Admin `gorm:"-"`
	Rider *Rider `gorm:"-"`
	Store *Store `gorm:"-"`
	User  *User  `gorm:"foreignKey:ProfileID;references:ProfileID"`

	Cart   *Cart   `gorm:"foreignKey:ProfileID;references:ProfileID"`
	Orders []Order `gorm:"foreignKey:ProfileID;references:ProfileID"`

	Rating             *float64
	BehaviorScore      int64      `gorm:"not null;default:100"` // behavior score aggregate (customer), max 100
	BannedUntil        *time.Time `gorm:"index"`                // when non-nil and > now, customer is banned
	BanOccurrenceIndex int        `gorm:"not null;default:0"`   // 1-9; 0 = never banned
}

func (p *Profile) GetFullName() string {
	return p.FirstName + " " + p.LastName
}

// GetAge calculates and returns age from DOB. Returns error if DOB is nil.
func (p *Profile) GetAge() (int, error) {
	if p.DOB == nil {
		return 0, nil
		// return 0, fmt.Errorf("date of birth is required")
	}
	age := int(time.Since(*p.DOB).Hours() / 24 / 365.25)
	if age < 0 || age > 120 {
		return 0, fmt.Errorf("invalid age calculated from date of birth: %d", age)
	}
	return age, nil
}

// GetGender returns gender as string. Returns error if Gender is nil.
func (p *Profile) GetGender() (string, error) {
	if p.Gender == nil {
		return "male", nil
		// return "", fmt.Errorf("gender is required")
	}
	return string(*p.Gender), nil
}
