package entity

import "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"

type FoodCategory struct {
	database.BaseEntity
	FoodCategoryID int64 `gorm:"primaryKey;autoIncrement"`

	FoodCategoryName        string `gorm:"unique"`
	FoodCategoryDescription *string

	Menus []Menu
}
