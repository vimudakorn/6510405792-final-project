package test

import (
	"context"
	"strconv"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	domainUsecase "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	usecaseimpl "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase/impl"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type fakeOrderRepo struct {
	orderByID          map[int64]*entity.Order
	pendingOrders      []*entity.Order
	timeoutCandidate   []*entity.Order
	updatedStatus      map[int64]types.OrderStatusType
	activeCountByRider map[int64]int64
}

func newFakeOrderRepo() *fakeOrderRepo {
	return &fakeOrderRepo{
		orderByID:          make(map[int64]*entity.Order),
		updatedStatus:      make(map[int64]types.OrderStatusType),
		activeCountByRider: make(map[int64]int64),
	}
}

func (f *fakeOrderRepo) CreateOrder(context.Context, *entity.Order) error { return nil }
func (f *fakeOrderRepo) UpdateTotalPrice(context.Context, int64, float64) error {
	return nil
}
func (f *fakeOrderRepo) FindOrderByID(_ context.Context, orderID int64) (*entity.Order, error) {
	return f.orderByID[orderID], nil
}
func (f *fakeOrderRepo) UpdateRiderFromRiderID(context.Context, int64, int64) error { return nil }
func (f *fakeOrderRepo) UpdateStatus(_ context.Context, orderID int64, updatedStatus types.OrderStatusType) error {
	f.updatedStatus[orderID] = updatedStatus
	if ord, ok := f.orderByID[orderID]; ok && ord != nil {
		ord.Status = updatedStatus
	}
	return nil
}
func (f *fakeOrderRepo) FindOrderHistoryWithOffsetPagination(context.Context, *offset_pagination.PageOptionsDto, bool, repository.OrderHistoryListScope) ([]*entity.Order, int64, error) {
	return nil, 0, nil
}
func (f *fakeOrderRepo) FindActiveOrdersByProfileID(context.Context, interface{}) ([]*entity.Order, error) {
	return nil, nil
}
func (f *fakeOrderRepo) FindPendingOrders(context.Context) ([]*entity.Order, error) {
	return f.pendingOrders, nil
}
func (f *fakeOrderRepo) FindFindingOrdersWithoutRider(context.Context) ([]*entity.Order, error) {
	return nil, nil
}
func (f *fakeOrderRepo) FindActiveOrdersInStatuses(context.Context, []types.OrderStatusType) ([]*entity.Order, error) {
	return f.timeoutCandidate, nil
}
func (f *fakeOrderRepo) CountActiveOrdersByRiderID(_ context.Context, riderID int64) (int64, error) {
	return f.activeCountByRider[riderID], nil
}
func (f *fakeOrderRepo) ListCompletedOrders(context.Context) ([]*entity.Order, error) { return nil, nil }
func (f *fakeOrderRepo) SumRiderTransportEarningsBetween(context.Context, int64, time.Time, time.Time) (float64, error) {
	return 0, nil
}

type fakeBehaviorScoreUsecase struct {
	calls        []*domainUsecase.RecordBehaviorScoreInput
	existsByCode map[string]bool
}

func (f *fakeBehaviorScoreUsecase) RecordEvent(_ context.Context, input *domainUsecase.RecordBehaviorScoreInput) error {
	f.calls = append(f.calls, input)
	return nil
}
func (f *fakeBehaviorScoreUsecase) RecordEventInTx(context.Context, *domainUsecase.RecordBehaviorScoreInput) error {
	return nil
}
func (f *fakeBehaviorScoreUsecase) ProcessExpiredBans(context.Context) error { return nil }
func (f *fakeBehaviorScoreUsecase) ListEventsByOrderID(context.Context, int64) ([]*entity.BehaviorScoreEvent, error) {
	return nil, nil
}
func (f *fakeBehaviorScoreUsecase) ExistsEventByOrderAndCode(_ context.Context, orderID int64, eventCode string) (bool, error) {
	if f.existsByCode == nil {
		return false, nil
	}
	return f.existsByCode[eventCode+"#"+strconv.FormatInt(orderID, 10)], nil
}
func (f *fakeBehaviorScoreUsecase) FindBehaviorScoreDeductionLogsPagination(context.Context, *model.FindBehaviorScoreDeductionLogsPaginationRequest) (*model.FindBehaviorScoreDeductionLogsPaginationResponse, error) {
	return nil, nil
}

func markExistsKey(orderID int64, code string) string {
	return code + "#" + strconv.FormatInt(orderID, 10)
}

func newOrderUsecaseForTest(orderRepo repository.OrderRepository, behavior domainUsecase.BehaviorScoreUsecase) *usecaseimpl.OrderUsecaseImpl {
	orderUC := usecaseimpl.NewOrderRepositoryImpl(
		orderRepo,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		behavior,
		nil,
		nil,
	)
	return orderUC.(*usecaseimpl.OrderUsecaseImpl)
}

func TestRecoverPendingAcceptTimers_RecordsStorePenaltyWhenAutoCanceled(t *testing.T) {
	repo := newFakeOrderRepo()
	behavior := &fakeBehaviorScoreUsecase{}
	orderID := int64(202)
	storeID := int64(88)
	oldPending := &entity.Order{
		OrderID:   orderID,
		StoreID:   storeID,
		Status:    types.OrderStatusTypePending,
		ProfileID: uuid.New(),
		BaseEntity: database.BaseEntity{
			CreatedAt: time.Now().Add(-11 * time.Minute),
		},
	}
	repo.pendingOrders = []*entity.Order{oldPending}
	repo.orderByID[orderID] = oldPending
	uc := newOrderUsecaseForTest(repo, behavior)

	uc.RecoverPendingAcceptTimers(context.Background())

	if got := repo.updatedStatus[orderID]; got != types.OrderStatusTypeCanceled {
		t.Fatalf("expected canceled status from recovery, got %v", got)
	}
	if len(behavior.calls) != 1 {
		t.Fatalf("expected 1 behavior call from recovery, got %d", len(behavior.calls))
	}
	if behavior.calls[0].EventCode != types.BehaviorEventCodeOrderCanceledByStore {
		t.Fatalf("expected event %q, got %q", types.BehaviorEventCodeOrderCanceledByStore, behavior.calls[0].EventCode)
	}
}

func TestProcessBehaviorTimeoutPenalties_ApplyExpectedCodesOnce(t *testing.T) {
	repo := newFakeOrderRepo()
	behavior := &fakeBehaviorScoreUsecase{
		existsByCode: map[string]bool{},
	}
	now := time.Now()
	riderID := int64(701)
	profilePickup := uuid.New()
	alreadyDeductedOrderID := int64(804)
	behavior.existsByCode[markExistsKey(alreadyDeductedOrderID, types.BehaviorEventCodeRiderDeliveryLate)] = true

	repo.activeCountByRider[riderID] = 2
	repo.timeoutCandidate = []*entity.Order{
		{
			OrderID:   801,
			OrderType: types.TransportTypeDelivery,
			Status:    types.OrderStatusTypePreparing,
			StoreID:   11,
			BaseEntity: database.BaseEntity{
				UpdatedAt: now.Add(-41 * time.Minute),
			},
		},
		{
			OrderID:   802,
			OrderType: types.TransportTypeDelivery,
			Status:    types.OrderStatusTypePickingUp,
			RiderID:   &riderID,
			BaseEntity: database.BaseEntity{
				UpdatedAt: now.Add(-61 * time.Minute),
			},
		},
		{
			OrderID:   803,
			OrderType: types.TransportTypePickup,
			Status:    types.OrderStatusTypePickingUp,
			ProfileID: profilePickup,
			BaseEntity: database.BaseEntity{
				UpdatedAt: now.Add(-51 * time.Minute),
			},
		},
		{
			OrderID:   alreadyDeductedOrderID,
			OrderType: types.TransportTypeDelivery,
			Status:    types.OrderStatusTypeDelivering,
			RiderID:   &riderID,
			BaseEntity: database.BaseEntity{
				UpdatedAt: now.Add(-100 * time.Minute),
			},
		},
	}
	uc := newOrderUsecaseForTest(repo, behavior)

	uc.ProcessBehaviorTimeoutPenalties(context.Background())

	if len(behavior.calls) != 3 {
		t.Fatalf("expected 3 new penalty events, got %d", len(behavior.calls))
	}
	if behavior.calls[0].EventCode != types.BehaviorEventCodeStoreRiderWaitReadyTimeout {
		t.Fatalf("expected first event %q, got %q", types.BehaviorEventCodeStoreRiderWaitReadyTimeout, behavior.calls[0].EventCode)
	}
	if behavior.calls[1].EventCode != types.BehaviorEventCodeRiderPickupLate {
		t.Fatalf("expected second event %q, got %q", types.BehaviorEventCodeRiderPickupLate, behavior.calls[1].EventCode)
	}
	if behavior.calls[2].EventCode != types.BehaviorEventCodeCustomerPickupLate {
		t.Fatalf("expected third event %q, got %q", types.BehaviorEventCodeCustomerPickupLate, behavior.calls[2].EventCode)
	}
}
