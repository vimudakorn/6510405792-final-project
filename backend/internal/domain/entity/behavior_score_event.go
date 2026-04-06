package entity

import (
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

// BehaviorScoreEvent records a single behavior score event (e.g. rider cancel, store slow prep).
// Exactly one of TargetRiderID, TargetStoreID, TargetProfileID must be set, matching the event_code's target role.
type BehaviorScoreEvent struct {
	database.BaseEntity
	BehaviorScoreEventID int64 `gorm:"primaryKey;autoIncrement"`

	EventCode string `gorm:"type:varchar(64);not null;index"`

	OrderID *int64 `gorm:"index"`

	// Exactly one of these must be non-nil, matching the event type's target role
	TargetRiderID   *int64     `gorm:"index"`
	TargetStoreID   *int64     `gorm:"index"`
	TargetProfileID *uuid.UUID `gorm:"type:uuid;index"`

	ScoreDelta int64   `gorm:"not null"`
	Comment    *string `gorm:"type:text"`
}
