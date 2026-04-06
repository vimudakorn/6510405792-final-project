package usecase

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

// RecordBehaviorScoreInput specifies one behavior score event. Exactly one of TargetRiderID, TargetStoreID, TargetProfileID must be set.
type RecordBehaviorScoreInput struct {
	EventCode       string
	OrderID         *int64
	TargetRiderID   *int64
	TargetStoreID   *int64
	TargetProfileID *uuid.UUID
	Comment         *string
}

type BehaviorScoreUsecase interface {
	// RecordEvent creates a behavior_score_event and updates the target's BehaviorScore in one transaction.
	// eventCode must be a valid constant from types (e.g. types.BehaviorEventCodeRiderCancel).
	RecordEvent(ctx context.Context, input *RecordBehaviorScoreInput) error
	// RecordEventInTx does the same as RecordEvent but uses the existing transaction in ctx (no new tx).
	// Use when calling from another usecase that already runs inside txManager.Do.
	RecordEventInTx(ctx context.Context, input *RecordBehaviorScoreInput) error
	// ProcessExpiredBans finds bans that have expired, sets the target's behavior_score to 60, and marks the ban as served.
	// Intended to be called from a cron job.
	ProcessExpiredBans(ctx context.Context) error
	// ListEventsByOrderID returns behavior score events linked to the order (oldest first).
	ListEventsByOrderID(ctx context.Context, orderID int64) ([]*entity.BehaviorScoreEvent, error)
	// ExistsEventByOrderAndCode checks if the order already has this behavior event code.
	ExistsEventByOrderAndCode(ctx context.Context, orderID int64, eventCode string) (bool, error)
	// FindBehaviorScoreDeductionLogsPagination returns paginated behavior_score_events with score_delta < 0 (admin audit). Optional q filters allowlisted columns.
	FindBehaviorScoreDeductionLogsPagination(ctx context.Context, req *model.FindBehaviorScoreDeductionLogsPaginationRequest) (*model.FindBehaviorScoreDeductionLogsPaginationResponse, error)
}
