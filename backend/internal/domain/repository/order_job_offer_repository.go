package repository

import (
	"context"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type OrderJobOfferRepository interface {
	Create(ctx context.Context, offer *entity.OrderJobOffer) error
	DeleteByOrderID(ctx context.Context, orderID int64) error
	// FindPendingExpiredByOrderID returns offers with status=pending and expires_at <= now (need to process/penalize)
	FindPendingExpiredByOrderID(ctx context.Context, orderID int64, now time.Time) ([]*entity.OrderJobOffer, error)
	// FindOfferedRiderIDsByOrderID returns all rider IDs ever offered this order (for excluded list)
	FindOfferedRiderIDsByOrderID(ctx context.Context, orderID int64) ([]int64, error)
	// UpdateStatusToExpired marks the given offers as expired
	UpdateStatusToExpired(ctx context.Context, offerIDs []int64) error
	// IsRiderOfferedForOrder returns true if this rider (by profileID) was offered the order (any status).
	IsRiderOfferedForOrder(ctx context.Context, orderID int64, riderProfileID interface{}) (bool, error)
	// HasValidPendingOfferForOrder returns true if this rider has a pending, non-expired offer for this order.
	// Used to reject acceptance when the job offer has already expired.
	HasValidPendingOfferForOrder(ctx context.Context, orderID int64, riderProfileID uuid.UUID, now time.Time) (bool, error)
	// DeletePendingByRiderProfileID deletes all pending, non-expired job offers for this rider (by profileID)
	// across all orders. Used when the rider accepts one job so that other offers can be re-sent in future rounds.
	DeletePendingByRiderProfileID(ctx context.Context, riderProfileID uuid.UUID, now time.Time) error
	// FindPendingOrderIDsByRiderProfileID returns order IDs that have pending, non-expired offers for this rider.
	// Used when rider goes not_ready so we can re-offer those orders to others and optionally penalize.
	FindPendingOrderIDsByRiderProfileID(ctx context.Context, riderProfileID uuid.UUID, now time.Time) ([]int64, error)
	// FindPendingOfferIDsByRiderProfileID returns order_job_offer_id for all pending, non-expired offers for this rider.
	// Used when rider goes not_ready without active order so we can mark them expired (keep rider in excluded list).
	FindPendingOfferIDsByRiderProfileID(ctx context.Context, riderProfileID uuid.UUID, now time.Time) ([]int64, error)
}
