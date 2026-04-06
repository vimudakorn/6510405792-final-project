package entity

import (
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

type AttributeValue struct {
	database.BaseEntity
	AttributeValueID int64 `gorm:"primaryKey;autoIncrement"`

	AttributeID int64
	//  Attribute   Attribute `gorm:"foreignKey:AttributeID;references:AttributeID"`

	Topic string
	Price float64 `gorm:"type:decimal(10,2)"`

	// Q: is it need to have avaliable status
}
