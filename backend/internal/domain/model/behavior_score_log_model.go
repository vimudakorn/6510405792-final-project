package model

import (
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

// FindBehaviorScoreDeductionLogsPaginationRequest lists deduction behavior_score_events (admin); q uses project query syntax on allowlisted columns.
type FindBehaviorScoreDeductionLogsPaginationRequest struct {
	base.UniversalPaginationRequest
}

// FindBehaviorScoreDeductionLogsPaginationResponse is the paginated list of deduction logs.
type FindBehaviorScoreDeductionLogsPaginationResponse struct {
	Events     []BehaviorScoreDeductionLogResponse `json:"events"`
	Pagination interface{}                           `json:"pagination"`
}

// BehaviorScoreDeductionLogResponse is one behavior score event that reduced score (score_delta < 0).
type BehaviorScoreDeductionLogResponse struct {
	BehaviorScoreEventID int64          `json:"behavior_score_event_id"`
	EventCode            string         `json:"event_code"`
	EventTitle           string         `json:"event_title"`
	EventDescription     string         `json:"event_description"`
	ScoreDelta           int64          `json:"score_delta"`
	Comment              *string        `json:"comment,omitempty"`
	CreatedAt            time.Time      `json:"created_at"`
	TargetRole           types.RoleType `json:"target_role"`
	TargetProfileID      *uuid.UUID     `json:"target_profile_id,omitempty"`
	TargetRiderID        *int64         `json:"target_rider_id,omitempty"`
	TargetStoreID        *int64         `json:"target_store_id,omitempty"`
}
