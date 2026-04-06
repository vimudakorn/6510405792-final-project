package entity

import (
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

type RiderReview struct {
	database.BaseEntity
	RiderReviewID int64 `gorm:"primaryKey;autoIncrement"`

	OrderID           int64     `gorm:"not null;index;uniqueIndex:idx_rider_review_order_reviewer"`
	ReviewerProfileID uuid.UUID `gorm:"type:uuid;not null;index;uniqueIndex:idx_rider_review_order_reviewer"`
	RiderID           int64     `gorm:"not null;index"`
	Stars             int64     `gorm:"not null"`
	Comment           *string   `gorm:"type:text"`
}
