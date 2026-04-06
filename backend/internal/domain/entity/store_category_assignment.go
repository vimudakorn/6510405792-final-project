package entity

import "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"

type StoreCategoryAssignment struct {
	database.BaseEntity
	StoreCategoryAssignmentID int64 `gorm:"primaryKey;autoIncrement"`
	// Composite unique: one row per (store, category); many categories per store, same category on many stores.
	StoreCategoryID int64 `gorm:"uniqueIndex:idx_store_category_assignment_pair"`
	StoreID         int64 `gorm:"uniqueIndex:idx_store_category_assignment_pair"`

	StoreCategory StoreCategory
	Store         Store
}
