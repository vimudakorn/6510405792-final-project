package entity

import (
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

type CartItem struct {
	database.BaseEntity
	CartItemID int64 `gorm:"primaryKey;autoIncrement"`

	CartID int64 `gorm:"not null"`
	Cart   Cart  `gorm:"foreignKey:CartID"`

	MenuID                  int64                    `gorm:"not null"`
	Menu                    Menu                     `gorm:"foreignKey:MenuID;references:MenuID"`
	Quantity                int64                    `gorm:"not null"`
	CartItemAttributeValues []CartItemAttributeValue `gorm:"foreignKey:CartItemID"`
	AdditionalRequest       *string                  `gorm:"type:text"`
}
