package usecase

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type OrderUsecase interface {
	CreateOrder(ctx context.Context, req *model.OrderCreateRequest) (*model.OrderHistoryDetailReponse, error)
	// UpdateOrderStatus drives PATCH order status. behavior_event_code, comment, type are optional and only valid when req.Status is canceled; see model.OrderUpdateStatusRequest.
	UpdateOrderStatus(ctx context.Context, req *model.OrderUpdateStatusRequest) error
	// ReportOrderStoreBehavior records allowlisted behavior events: customer (store wrong / rider delivery issues) or store (rider no-contact at pickup).
	ReportOrderStoreBehavior(ctx context.Context, req *model.OrderBehaviorReportRequest) error
	// ListOrderBehaviorEvents returns behavior score events for the order (participant or admin).
	ListOrderBehaviorEvents(ctx context.Context, orderID int64) ([]model.OrderBehaviorEventResponse, error)
	// ListCancelBehaviorOptions returns allowlisted cancel behavior_event_code values for the given participant type (query type=store|rider).
	ListCancelBehaviorOptions(ctx context.Context, orderID int64, participantType string) ([]model.OrderBehaviorOptionResponse, error)
	// ListReportBehaviorOptions returns allowlisted report behavior codes for type=user|store.
	ListReportBehaviorOptions(ctx context.Context, orderID int64, participantType string) ([]model.OrderBehaviorOptionResponse, error)
	UpdateRiderLocation(ctx context.Context, orderID int64, latitude, longitude float64) error
	FindOrderHistoryPagination(ctx context.Context, req *model.FindOrderHistoryPaginationRequest) (*model.FindOrderHistoryPaginationResponse, error)
	FindOrderDetail(ctx context.Context, orderID int64, detailType string) (*model.OrderHistoryDetailReponse, error)
	GetActiveOrders(ctx context.Context) ([]*model.OrderStatusResponse, error)
	JoinOrderRoom(ctx context.Context, socketID string, orderID int64) error
	LeaveOrderRoom(ctx context.Context, socketID string, orderID int64) error
	// TryOfferFindingOrders attempts to offer finding orders to ready riders (e.g. when a rider becomes ready)
	TryOfferFindingOrders(ctx context.Context)
	// OnRiderNotReady is called when a rider sets themselves not ready. If they had pending job offers,
	// deducts behavior score, removes those offers, and re-offers the orders to other riders.
	OnRiderNotReady(ctx context.Context, riderProfileID uuid.UUID)
}
