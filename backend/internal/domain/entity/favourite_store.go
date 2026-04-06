package entity

import (
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

type FavouriteStore struct {
	database.BaseEntity
	FavouriteStoreID int64     `gorm:"primaryKey;autoIncrement"`
	ProfileID        uuid.UUID `gorm:"type:uuid;index"`
	StoreID          int64     `gorm:"index"`

	Profile *Profile `gorm:"foreignKey:ProfileID;references:ProfileID"`
	Store   *Store   `gorm:"foreignKey:StoreID;references:StoreID"`
}
