package entity

import "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"

type OrderItem struct {
	database.BaseEntity
	OrderItemID int64 `gorm:"primaryKey;autoIncrement"`
	OrderID     int64
	MenuID      int64
	Quantity    int64

	SnapshotMenuName      string
	SnapshotMenuPrice     float64 `gorm:"type:decimal(10,2)"`
	SnapshotMenuAttrValue *string

	PriceAtPurchase   float64 `gorm:"type:decimal(10,2)"` // price per unit
	AdditionalRequest *string
}
