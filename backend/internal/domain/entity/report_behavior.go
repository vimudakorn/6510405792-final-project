package entity

import (
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type ReportBehavior struct {
	database.BaseEntity
	ReportBehaviorID int64 `gorm:"primaryKey;autoIncrement"`

	OrderID      int64          `gorm:"not null;index"`
	Reporter     uuid.UUID      `gorm:"not null;index"`
	ReporterRole types.RoleType `gorm:"not null"`
	TargetRole   types.RoleType `gorm:"not null"`

	// Only one of these must be non-nil
	Customer *uuid.UUID `gorm:"index"`
	Rider    *int64     `gorm:"index"`
	Store    *int64     `gorm:"index"`

	Comment string `gorm:"type:text"`
	Score   int64  `gorm:"not null;default:0"`
}
