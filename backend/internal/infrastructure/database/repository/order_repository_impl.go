package repository

import (
	"context"
	"errors"
	"strconv"
	"strings"
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
	"gorm.io/gorm"
)

type OrderRepositoryImpl struct {
	db *gorm.DB
}

func NewOrderRepositoryImpl(db *gorm.DB) repository.OrderRepository {
	return &OrderRepositoryImpl{db: db}
}

// getQueryParser returns a configured query parser for user queries
func (ur *OrderRepositoryImpl) getQueryParser() *utils.QueryParser {
	return utils.NewQueryParser()
}

// CreateOrder implements repository.OrderRepository.
func (o *OrderRepositoryImpl) CreateOrder(ctx context.Context, order *entity.Order) error {
	db := database.GetDB(ctx, o.db)
	order.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(order).Error
}

// UpdateTotalPrice implements repository.OrderRepository.
func (o *OrderRepositoryImpl) UpdateTotalPrice(ctx context.Context, orderID int64, totalPrice float64) error {
	db := database.GetDB(ctx, o.db)
	existing := &entity.Order{}
	if err := db.WithContext(ctx).Where("order_id = ?", orderID).First(existing).Error; err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil
		}
		return err
	}

	// Update only the fields that are provided
	existing.TotalPrice = totalPrice
	existing.SetUpdatedBy(ctx)

	// Q: need to update version or not => cuz we create order can then calculate totalprice after that
	result := db.WithContext(ctx).Model(existing).
		Where("order_id = ? AND version = ?", existing.OrderID, existing.Version).
		Save(existing)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}
	return nil
}

// FindOrderByID implements repository.OrderRepository.
func (o *OrderRepositoryImpl) FindOrderByID(ctx context.Context, orderID int64) (*entity.Order, error) {
	order := &entity.Order{}
	db := database.GetDB(ctx, o.db)
	err := db.WithContext(ctx).
		Preload("Items").
		Preload("Rider").
		Preload("Rider.Profile").
		Where("order_id = ?", orderID).First(order).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, err
		}
	}
	return order, nil
}

// UpdateRiderFromProfileID implements repository.OrderRepository.
func (o *OrderRepositoryImpl) UpdateRiderFromRiderID(ctx context.Context, orderID int64, riderID int64) error {
	db := database.GetDB(ctx, o.db)
	existing := &entity.Order{}
	if err := db.WithContext(ctx).Where("order_id = ?", orderID).First(existing).Error; err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil
		}
		return err
	}

	// Update only the fields that are provided
	// get rider id from profile id
	existing.RiderID = &riderID
	existing.SetUpdatedBy(ctx)

	result := db.WithContext(ctx).Model(existing).
		Where("order_id = ? AND version = ?", existing.OrderID, existing.Version).
		Save(existing)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}
	return nil
}

// UpdateStatus implements repository.OrderRepository.
func (o *OrderRepositoryImpl) UpdateStatus(ctx context.Context, orderID int64, updatedStatus types.OrderStatusType) error {
	db := database.GetDB(ctx, o.db)
	existing := &entity.Order{}
	if err := db.WithContext(ctx).Where("order_id = ?", orderID).First(existing).Error; err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil
		}
		return err
	}

	existing.Status = updatedStatus
	existing.SetUpdatedBy(ctx)
	if updatedStatus == types.OrderStatusTypeCompleted && existing.CompletedAt == nil {
		now := time.Now()
		existing.CompletedAt = &now
	}

	result := db.WithContext(ctx).Model(existing).
		Where("order_id = ? AND version = ?", existing.OrderID, existing.Version).
		Save(existing)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}
	return nil
}

func (o *OrderRepositoryImpl) applyOrderHistoryListScope(query *gorm.DB, scope repository.OrderHistoryListScope) *gorm.DB {
	switch scope.Kind {
	case repository.OrderHistoryScopeAdmin:
		return query
	case repository.OrderHistoryScopeCustomer:
		return query.Where("orders.profile_id = ?", scope.ProfileID)
	case repository.OrderHistoryScopeRider:
		return query.Where("orders.rider_id = ?", scope.RiderID)
	case repository.OrderHistoryScopeStore:
		return query.Where("orders.store_id = ?", scope.StoreID)
	default:
		return query.Where("orders.profile_id = ?", scope.ProfileID)
	}
}

// FindOrderHistoryWithOffsetPagination implements repository.OrderRepository.
func (o *OrderRepositoryImpl) FindOrderHistoryWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto, withRiderPreload bool, scope repository.OrderHistoryListScope) ([]*entity.Order, int64, error) {
	// panic("unimplement")
	orders := []*entity.Order{}
	var totalCount int64

	db := database.GetDB(ctx, o.db)
	query := db.WithContext(ctx).Model(&entity.Order{}).
		Where("orders.active = ?", true)
	query = o.applyOrderHistoryListScope(query, scope)

	if withRiderPreload {
		query = query.Preload("Rider").Preload("Rider.Profile")
	}

	// Parse and apply filters
	var filters *orderQueryFilters
	if options.HasQuery() {
		var err error
		filters, err = o.parseQueryFilters(*options.GetQuery())
		if err != nil {
			return nil, 0, err
		}
		query, err = o.applyOrderFilters(query, filters)
		if err != nil {
			return nil, 0, err
		}
	}

	// Count total records
	countQuery := db.WithContext(ctx).Model(&entity.Order{}).Where("orders.active = ?", true)
	countQuery = o.applyOrderHistoryListScope(countQuery, scope)
	if filters != nil {
		var err error
		countQuery, err = o.applyOrderFilters(countQuery, filters)
		if err != nil {
			return nil, 0, err
		}
	}

	if err := countQuery.Count(&totalCount).Error; err != nil {
		if o.isColumnNotFoundError(err) {
			return []*entity.Order{}, 0, nil
		}
		return nil, 0, err
	}

	// Apply sorting if provided
	if options.IsSort() {
		sortBy := *options.GetSortBy()
		sortType := options.GetSortType().String()
		query = query.Order(sortBy + " " + sortType)
	} else {
		// Default sorting by created_at desc
		query = query.Order("orders.created_at DESC")
	}

	// Apply pagination
	offset := options.GetOffset()
	limit := options.GetSize()
	query = query.Offset(offset).Limit(limit)

	// Execute query
	if err := query.Find(&orders).Error; err != nil {
		// If column doesn't exist, return empty result instead of error
		if o.isColumnNotFoundError(err) {
			return []*entity.Order{}, 0, nil
		}
		return nil, 0, err
	}

	return orders, totalCount, nil
}

// FindActiveOrdersByProfileID finds active orders (not completed or canceled) for a profile
// This includes orders where the profile is customer, store owner, or rider
func (o *OrderRepositoryImpl) FindActiveOrdersByProfileID(ctx context.Context, profileID interface{}) ([]*entity.Order, error) {
	orders := []*entity.Order{}
	db := database.GetDB(ctx, o.db)

	// Find orders where:
	// 1. Profile is the customer (ProfileID matches)
	// 2. Profile is the store owner (Store.ProfileID matches)
	// 3. Profile is the rider (Rider.ProfileID matches)
	// And status is not completed or canceled
	err := db.WithContext(ctx).
		Preload("Store").
		Preload("Rider").
		Preload("Rider.Profile").
		Joins("LEFT JOIN stores ON orders.store_id = stores.store_id").
		Joins("LEFT JOIN riders ON orders.rider_id = riders.rider_id").
		Where("orders.status NOT IN ?", []types.OrderStatusType{types.OrderStatusTypeCompleted, types.OrderStatusTypeCanceled}).
		Where("(orders.profile_id = ? OR stores.profile_id = ? OR riders.profile_id = ?)",
			profileID, profileID, profileID).
		Order("orders.created_at DESC").
		Find(&orders).Error

	if err != nil {
		return nil, err
	}

	return orders, nil
}

func (o *OrderRepositoryImpl) FindPendingOrders(ctx context.Context) ([]*entity.Order, error) {
	orders := []*entity.Order{}
	db := database.GetDB(ctx, o.db)
	err := db.WithContext(ctx).
		Model(&entity.Order{}).
		Where("orders.active = ?", true).
		Where("orders.status = ?", types.OrderStatusTypePending).
		Find(&orders).Error
	if err != nil {
		return nil, err
	}
	return orders, nil
}

func (o *OrderRepositoryImpl) FindFindingOrdersWithoutRider(ctx context.Context) ([]*entity.Order, error) {
	orders := []*entity.Order{}
	db := database.GetDB(ctx, o.db)
	err := db.WithContext(ctx).
		Model(&entity.Order{}).
		Where("orders.active = ?", true).
		Where("orders.status = ?", types.OrderStatusTypeFinding).
		Where("orders.rider_id IS NULL").
		Find(&orders).Error
	if err != nil {
		return nil, err
	}
	return orders, nil
}

func (o *OrderRepositoryImpl) FindActiveOrdersInStatuses(ctx context.Context, statuses []types.OrderStatusType) ([]*entity.Order, error) {
	orders := []*entity.Order{}
	if len(statuses) == 0 {
		return orders, nil
	}
	db := database.GetDB(ctx, o.db)
	err := db.WithContext(ctx).
		Model(&entity.Order{}).
		Where("orders.active = ?", true).
		Where("orders.status IN ?", statuses).
		Find(&orders).Error
	if err != nil {
		return nil, err
	}
	return orders, nil
}

func (o *OrderRepositoryImpl) CountActiveOrdersByRiderID(ctx context.Context, riderID int64) (int64, error) {
	var count int64
	db := database.GetDB(ctx, o.db)
	err := db.WithContext(ctx).
		Model(&entity.Order{}).
		Where("orders.active = ?", true).
		Where("orders.rider_id = ?", riderID).
		Where("orders.status NOT IN ?", []types.OrderStatusType{types.OrderStatusTypeCompleted, types.OrderStatusTypeCanceled}).
		Count(&count).Error
	if err != nil {
		return 0, err
	}
	return count, nil
}

func (o *OrderRepositoryImpl) ListCompletedOrders(ctx context.Context) ([]*entity.Order, error) {
	orders := []*entity.Order{}
	db := database.GetDB(ctx, o.db)
	if err := db.WithContext(ctx).
		Model(&entity.Order{}).
		Where("orders.active = ?", true).
		Where("orders.status = ?", types.OrderStatusTypeCompleted).
		Find(&orders).Error; err != nil {
		return nil, err
	}
	return orders, nil
}

// SumRiderTransportEarningsBetween implements repository.OrderRepository.
func (o *OrderRepositoryImpl) SumRiderTransportEarningsBetween(ctx context.Context, riderID int64, startInclusive, endExclusive time.Time) (float64, error) {
	var total float64
	db := database.GetDB(ctx, o.db)
	err := db.WithContext(ctx).
		Model(&entity.Order{}).
		Select("COALESCE(SUM(transport_price), 0)").
		Where("orders.rider_id = ?", riderID).
		Where("orders.status = ?", types.OrderStatusTypeCompleted).
		Where("orders.order_type = ?", types.TransportTypeDelivery).
		Where("orders.completed_at IS NOT NULL").
		Where("orders.completed_at >= ? AND orders.completed_at < ?", startInclusive, endExclusive).
		Where("orders.active = ?", true).
		Scan(&total).Error
	if err != nil {
		return 0, err
	}
	return total, nil
}

// orderQueryFilters holds order-specific filters (rider_id, status IN) applied as AND to the whole query.
type orderQueryFilters struct {
	regularConditions []string
	riderID          *int64
	statuses         []string
}

func (s OrderRepositoryImpl) parseQueryFilters(queryStr string) (*orderQueryFilters, error) {
	filters := &orderQueryFilters{}

	conditions := strings.Split(queryStr, ",")
	for _, condition := range conditions {
		condition = strings.TrimSpace(condition)
		if condition == "" {
			continue
		}

		switch {
		case strings.HasPrefix(condition, "rider_id="):
			value := strings.TrimPrefix(condition, "rider_id=")
			if id, err := strconv.ParseInt(strings.TrimSpace(value), 10, 64); err == nil {
				filters.riderID = &id
			}
		case strings.HasPrefix(condition, "status="):
			value := strings.TrimPrefix(condition, "status=")
			for _, part := range strings.Split(value, "|") {
				part = strings.TrimSpace(part)
				if part != "" && !strings.Contains(part, "=") {
					filters.statuses = append(filters.statuses, part)
				} else if strings.Contains(part, "=") {
					if _, v, ok := strings.Cut(part, "="); ok {
						filters.statuses = append(filters.statuses, strings.TrimSpace(v))
					}
				}
			}
		default:
			filters.regularConditions = append(filters.regularConditions, condition)
		}
	}

	return filters, nil
}

// isColumnNotFoundError checks if the error is a PostgreSQL column not found error
func (s *OrderRepositoryImpl) isColumnNotFoundError(err error) bool {
	// panic("unimplement")
	if err == nil {
		return false
	}
	errStr := strings.ToLower(err.Error())
	// Check for PostgreSQL column not found errors
	return strings.Contains(errStr, "column") &&
		(strings.Contains(errStr, "does not exist") ||
			strings.Contains(errStr, "sqlstate 42703"))
}

// applyOrderFilters applies order-specific filters (rider_id, statuses) as AND to the whole query.
func (s *OrderRepositoryImpl) applyOrderFilters(query *gorm.DB, filters *orderQueryFilters) (*gorm.DB, error) {
	if filters.riderID != nil {
		query = query.Where("orders.rider_id = ?", *filters.riderID)
	}
	if len(filters.statuses) > 0 {
		query = query.Where("orders.status IN ?", filters.statuses)
	}
	if len(filters.regularConditions) > 0 {
		queryParser := s.getQueryParser()
		regularQuery := strings.Join(filters.regularConditions, ",")
		groups, err := queryParser.ParseQuery(regularQuery)
		if err != nil {
			return query, err
		}
		if len(groups) > 0 {
			whereClause, args := queryParser.BuildGORMWhere(groups)
			if whereClause != "" {
				query = query.Where(whereClause, args...)
			}
		}
	}
	return query, nil
}
