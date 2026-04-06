package entity

import (
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

type Attribute struct {
	database.BaseEntity
	AttributeID int64 `gorm:"primaryKey;autoIncrement"`
	MenuID      int64

	Topic         string
	IsRequired    bool
	IsMultiple    bool
	SelectedCount int64

	AttributeValues []AttributeValue
}
