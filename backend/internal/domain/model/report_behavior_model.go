package model

import (
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type ReportBehaviorCreateRequest struct {
	OrderID      int64          `json:"order_id" validate:"required"`
	Reporter     int64          `json:"reporter" validate:"required"`
	ReporterRole types.RoleType `json:"reporter_role" validate:"required"`
	ReportTo     types.RoleType `json:"report_to" validate:"required"`
	Comment      string         `json:"comment"`
	Score        int64          `json:"score" validate:"required"`
}

type FindReportBehaviorPaginationRequest struct {
	base.UniversalPaginationRequest
}

type FindReportBehaviorPaginationResponse struct {
	ReportBehaviors []ReportBehaviorResponse `json:"report_behaviors"`
	Pagination      interface{}              `json:"pagination"`
}

type ReportBehaviorResponse struct {
	ReportBehaviorID int64                `json:"report_behavior_id"`
	OrderID          int64                `json:"order_id"`
	ReporterInfo     ReporterInfoResponse `json:"reporter_info"`
	TargetInfo       TargetResponse       `json:"target_info"`
	Comment          *string              `json:"comment"`
	Score            int64                `json:"score"`
}

type ReporterInfoResponse struct {
	ReporterID   uuid.UUID      `json:"reporter_id"`
	ReporterName string         `json:"reporter_name"`
	ReporterRole types.RoleType `json:"reporter_role"`
}

type TargetResponse struct {
	TargetID   uuid.UUID      `json:"target_id"`
	TargetName string         `json:"target_name"`
	TargetRole types.RoleType `json:"target_role"`
}

// type ReportBehavior struct {
// 	database.BaseEntity
// 	ReportBehaviorID int64 `gorm:"primaryKey;autoIncrement"`

// 	OrderID  int64 `gorm:"not null;index"`
// 	Reporter int64 `gorm:"not null;index"`

// 	// Only one of these must be non-nil
// 	Profile *int64 `gorm:"index"`
// 	Rider   *int64 `gorm:"index"`
// 	Store   *int64 `gorm:"index"`

// 	Comment string  `gorm:"type:text"`
// 	Score   float64 `gorm:"not null;default:0"`
// }
