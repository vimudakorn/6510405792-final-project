package repository

import (
	"context"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

// OrderHistoryScopeKind selects which rows are visible for paginated order history.
type OrderHistoryScopeKind int

const (
	OrderHistoryScopeCustomer OrderHistoryScopeKind = iota
	OrderHistoryScopeAdmin
	OrderHistoryScopeRider
	OrderHistoryScopeStore
)

// OrderHistoryListScope is applied in the repository as mandatory AND filters (before optional q filters).
type OrderHistoryListScope struct {
	Kind      OrderHistoryScopeKind
	ProfileID uuid.UUID // Customer: orders.profile_id
	RiderID   int64     // Rider: orders.rider_id
	StoreID   int64     // Store: orders.store_id
}

type OrderRepository interface {
	CreateOrder(ctx context.Context, order *entity.Order) error
	UpdateTotalPrice(ctx context.Context, orderID int64, totalPrice float64) error
	FindOrderByID(ctx context.Context, orderID int64) (*entity.Order, error)
	UpdateRiderFromRiderID(ctx context.Context, orderID int64, riderID int64) error
	UpdateStatus(ctx context.Context, orderID int64, updatedStatus types.OrderStatusType) error
	FindOrderHistoryWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto, withRiderPreload bool, scope OrderHistoryListScope) ([]*entity.Order, int64, error)
	FindActiveOrdersByProfileID(ctx context.Context, profileID interface{}) ([]*entity.Order, error)
	FindPendingOrders(ctx context.Context) ([]*entity.Order, error)
	FindFindingOrdersWithoutRider(ctx context.Context) ([]*entity.Order, error)
	FindActiveOrdersInStatuses(ctx context.Context, statuses []types.OrderStatusType) ([]*entity.Order, error)
	CountActiveOrdersByRiderID(ctx context.Context, riderID int64) (int64, error)
	// Export/reporting
	ListCompletedOrders(ctx context.Context) ([]*entity.Order, error)
	// SumRiderTransportEarningsBetween sums transport_price for completed delivery orders for the rider
	// with completed_at in [startInclusive, endExclusive).
	SumRiderTransportEarningsBetween(ctx context.Context, riderID int64, startInclusive, endExclusive time.Time) (float64, error)
}
