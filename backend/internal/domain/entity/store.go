package entity

import (
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type Store struct {
	database.BaseEntity
	StoreID   int64     `gorm:"primaryKey;autoIncrement"`
	ProfileID uuid.UUID `gorm:"type:uuid;index"`

	StoreType   types.StoreType   `gorm:"not null"`
	StoreStatus types.StoreStatus `gorm:"not null"`

	StoreImagePath string

	StoreName   string
	Address     string
	Latitude    float64 `gorm:"index:idx_stores_lat_long,priority:1"` // composite index for ListActiveStoresWithinRadius bounding-box
	Longitude   float64 `gorm:"index:idx_stores_lat_long,priority:2"`
	PhoneNumber string

	Profile  *Profile `gorm:"foreignKey:ProfileID;references:ProfileID"`
	OpenTime []OpenTime
	Menu     []Menu

	StoreCategoryAssignment []StoreCategoryAssignment
	// FavouriteStore relationship - Store can be favourited by many profiles
	// Foreign key is defined in FavouriteStore entity, not here (use gorm:"-" to avoid creating FK constraint)
	FavouriteStore []FavouriteStore `gorm:"-"`
	IsVerify       bool             `gorm:"default=false"`

	Rating               *float64
	ReviewCount          int64      `gorm:"not null;default:0"`   // only from customer report
	BehaviorScore        int64      `gorm:"not null;default:100"` // behavior score aggregate (store), max 100
	BannedUntil          *time.Time `gorm:"index"`                // when non-nil and > now, store is banned
	BanOccurrenceIndex   int        `gorm:"not null;default:0"`   // 1-9; 0 = never banned
}
