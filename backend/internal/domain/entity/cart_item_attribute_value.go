package entity

import "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"

type CartItemAttributeValue struct {
	database.BaseEntity

	CartItemAttributeValueID int64 `gorm:"primaryKey;autoIncrement"`

	CartItemID int64
	CartItem   CartItem `gorm:"foreignKey:CartItemID"`

	AttributeValueID int64
	AttributeValue   AttributeValue `gorm:"foreignKey:AttributeValueID;references:AttributeValueID"`

	IsActive bool
}
