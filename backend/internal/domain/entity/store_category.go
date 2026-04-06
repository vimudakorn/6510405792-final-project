package entity

import "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"

type StoreCategory struct {
	database.BaseEntity
	StoreCategoryID int64 `gorm:"primaryKey;autoIncrement"`

	CategoryName string `gorm:"unique"`
	CategoryDesc *string

	StoreCategoryAssignment []StoreCategoryAssignment
}
