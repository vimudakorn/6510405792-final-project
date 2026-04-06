package entity

import (
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

type StoreReview struct {
	database.BaseEntity
	StoreReviewID int64 `gorm:"primaryKey;autoIncrement"`

	OrderID           int64     `gorm:"not null;index;uniqueIndex:idx_store_review_order_reviewer"`
	ReviewerProfileID uuid.UUID `gorm:"type:uuid;not null;index;uniqueIndex:idx_store_review_order_reviewer"`
	StoreID           int64     `gorm:"not null;index"`
	Stars             int64     `gorm:"not null"`
	Comment           *string   `gorm:"type:text"`

	Profile *Profile `gorm:"foreignKey:ReviewerProfileID;references:ProfileID"`
}
