package repository

import (
	"context"
	"errors"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

// ErrInvalidBehaviorScoreEventQueryField is returned when q contains a field not allowlisted for behavior_score_events search.
var ErrInvalidBehaviorScoreEventQueryField = errors.New("invalid query field for behavior score event search")

// ErrInvalidBehaviorScoreEventQuerySyntax is returned when q cannot be parsed (QueryParser).
var ErrInvalidBehaviorScoreEventQuerySyntax = errors.New("invalid query syntax for behavior score event search")

type BehaviorScoreEventRepository interface {
	Create(ctx context.Context, event *entity.BehaviorScoreEvent) error
	FindByOrderID(ctx context.Context, orderID int64) ([]*entity.BehaviorScoreEvent, error)
	ExistsByOrderIDAndCode(ctx context.Context, orderID int64, eventCode string) (bool, error)
	// FindDeductionEventsWithOffsetPagination returns behavior_score_events with score_delta < 0 (deductions only), optional q filters (allowlisted columns).
	FindDeductionEventsWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.BehaviorScoreEvent, int64, error)
	// AddBehaviorScoreDelta updates the target's behavior_score by delta (atomic: SET behavior_score = LEAST(100, behavior_score + delta)).
	// Returns the new score after update. Exactly one of riderID, storeID, profileID must be non-nil, matching targetRole.
	AddBehaviorScoreDelta(ctx context.Context, targetRole types.RoleType, riderID *int64, storeID *int64, profileID *uuid.UUID, delta int64) (newScore int64, err error)
}
