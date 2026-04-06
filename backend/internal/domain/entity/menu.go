package entity

import (
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

type Menu struct {
	database.BaseEntity
	MenuID  int64 `gorm:"primaryKey;autoIncrement"`
	StoreID int64

	ImagePath string
	Topic     string

	// Q: if we use hard delete in food category -> broken?
	FoodCategoryID int64
	FoodCategory   *FoodCategory `gorm:"foreignKey:FoodCategoryID;references:FoodCategoryID"`

	IsSale        bool
	Name          string
	Description   *string
	Price         float64 `gorm:"type:decimal(10,2)"`
	Discount      float64 `gorm:"type:decimal(10,2);default:0"`
	SalePrice     float64 `gorm:"type:decimal(10,2)"`
	Stock         *int64
	StartDiscount *time.Time
	EndDiscount   *time.Time

	TotalOrderedQuantity int64

	Attributes []Attribute
}
