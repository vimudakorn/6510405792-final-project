package repository

import (
	"context"
	"errors"
	"fmt"
	"strconv"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
	"gorm.io/gorm"
)

type ReportBehaviorRepositoryImpl struct {
	db *gorm.DB
}

func NewReportBehaviorRepositoryImpl(db *gorm.DB) repository.ReportBehaviorRepository {
	return &ReportBehaviorRepositoryImpl{db: db}
}

// getQueryParser returns a configured query parser for user queries
func (ur *ReportBehaviorRepositoryImpl) getQueryParser() *utils.QueryParser {
	return utils.NewQueryParser()
}

// Create implements repository.ReportBehaviorRepository.
func (r *ReportBehaviorRepositoryImpl) Create(ctx context.Context, reportBehavior *entity.ReportBehavior) error {
	db := database.GetDB(ctx, r.db)
	reportBehavior.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(reportBehavior).Error
}

// FindByOrderAndReporter implements repository.ReportBehaviorRepository.
func (r *ReportBehaviorRepositoryImpl) FindByOrderAndReporter(ctx context.Context, orderID int64, reporterID uuid.UUID) (*entity.ReportBehavior, error) {
	reportBehavior := &entity.ReportBehavior{}
	db := database.GetDB(ctx, r.db)
	err := db.WithContext(ctx).Where("order_id = ? AND reporter = ?", orderID, reporterID).First(reportBehavior).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return reportBehavior, nil
}

// FindReportBehaviorWithOffsetPagination implements repository.ReportBehaviorRepository.
func (r *ReportBehaviorRepositoryImpl) FindReportBehaviorWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.ReportBehavior, int64, error) {
	reportBehaviors := []*entity.ReportBehavior{}
	var totalCount int64

	db := database.GetDB(ctx, r.db)
	query := db.WithContext(ctx).Model(&entity.ReportBehavior{}).
		Where("report_behaviors.active = ?", true)

	// Parse and apply filters
	var filters *queryFilters
	if options.HasQuery() {
		var err error
		filters, err = r.parseQueryFilters(*options.GetQuery())
		if err != nil {
			return nil, 0, err
		}
		query, err = r.applyFilters(query, filters)
		if err != nil {
			return nil, 0, err
		}
	}

	// Count total records
	countQuery := db.WithContext(ctx).Model(&entity.Store{}).Where("report_behaviors.active = ?", true)
	if filters != nil {
		var err error
		countQuery, err = r.applyFilters(countQuery, filters)
		if err != nil {
			return nil, 0, err
		}
	}

	// Count with DISTINCT if we have joins
	if filters != nil && (filters.minPrice != nil || filters.maxPrice != nil || len(filters.storeCategoryIDs) > 0) {
		var countResult []struct {
			Count int64
		}
		if err := countQuery.Select("COUNT(DISTINCT report_behaviors.report_behavior_id) as count").Scan(&countResult).Error; err != nil {
			// If column doesn't exist, return empty result instead of error
			if r.isColumnNotFoundError(err) {
				return []*entity.ReportBehavior{}, 0, nil
			}
			return nil, 0, err
		}
		if len(countResult) > 0 {
			totalCount = countResult[0].Count
		}
	} else {
		if err := countQuery.Count(&totalCount).Error; err != nil {
			// If column doesn't exist, return empty result instead of error
			if r.isColumnNotFoundError(err) {
				return []*entity.ReportBehavior{}, 0, nil
			}
			return nil, 0, err
		}
	}

	// Apply sorting if provided
	if options.IsSort() {
		sortBy := *options.GetSortBy()
		sortType := options.GetSortType().String()
		query = query.Order(sortBy + " " + sortType)
	} else {
		// Default sorting by created_at desc
		query = query.Order("report_behaviors.created_at DESC")
	}

	// Apply pagination
	offset := options.GetOffset()
	limit := options.GetSize()
	query = query.Offset(offset).Limit(limit)

	// Execute query
	if err := query.Find(&reportBehaviors).Error; err != nil {
		// If column doesn't exist, return empty result instead of error
		if r.isColumnNotFoundError(err) {
			return []*entity.ReportBehavior{}, 0, nil
		}
		return nil, 0, err
	}

	return reportBehaviors, totalCount, nil
}

// isColumnNotFoundError checks if the error is a PostgreSQL column not found error
func (s *ReportBehaviorRepositoryImpl) isColumnNotFoundError(err error) bool {
	if err == nil {
		return false
	}
	errStr := strings.ToLower(err.Error())
	// Check for PostgreSQL column not found errors
	return strings.Contains(errStr, "column") &&
		(strings.Contains(errStr, "does not exist") ||
			strings.Contains(errStr, "sqlstate 42703"))
}

func (s ReportBehaviorRepositoryImpl) parseQueryFilters(queryStr string) (*queryFilters, error) {
	// panic("unimplement")
	filters := &queryFilters{}

	conditions := strings.Split(queryStr, ",")
	for _, condition := range conditions {
		condition = strings.TrimSpace(condition)
		if condition == "" {
			continue
		}

		switch {
		case strings.HasPrefix(condition, "is_open="):
			value := strings.TrimPrefix(condition, "is_open=")
			if value == "true" {
				val := true
				filters.isOpen = &val
			} else if value == "false" {
				val := false
				filters.isOpen = &val
			}
		case strings.HasPrefix(condition, "min_price="):
			if price, err := strconv.ParseFloat(strings.TrimPrefix(condition, "min_price="), 64); err == nil {
				filters.minPrice = &price
			}
		case strings.HasPrefix(condition, "max_price="):
			if price, err := strconv.ParseFloat(strings.TrimPrefix(condition, "max_price="), 64); err == nil {
				filters.maxPrice = &price
			}
		case strings.HasPrefix(condition, "store_category_id="):
			value := strings.TrimPrefix(condition, "store_category_id=")
			ids := strings.Split(value, "|")
			for _, idStr := range ids {
				if id, err := strconv.ParseInt(strings.TrimSpace(idStr), 10, 64); err == nil {
					filters.storeCategoryIDs = append(filters.storeCategoryIDs, id)
				}
			}

		// Additional for order history pagination
		case strings.HasPrefix(condition, "status="):
			value := strings.TrimPrefix(condition, "status=")
			if value == string(types.OrderStatusTypeCompleted) {
				filters.status = &value
			}
		default:
			filters.regularConditions = append(filters.regularConditions, condition)
		}
	}

	return filters, nil
}

// applyFilters applies all filters to a query and returns the modified query
func (s *ReportBehaviorRepositoryImpl) applyFilters(query *gorm.DB, filters *queryFilters) (*gorm.DB, error) {
	// panic("unimplement")
	// Apply regular conditions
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

	// Apply is_open filter
	if filters.isOpen != nil {
		now := time.Now()
		currentDayOfWeek := int64(now.Weekday())
		if currentDayOfWeek == 0 {
			currentDayOfWeek = 7
		}
		currentTimeStr := now.Format("15:04:05")
		dayCondition := "open_times.day_of_week = ?"
		dayConditionArgs := []interface{}{currentDayOfWeek}
		if currentDayOfWeek == 7 {
			// Legacy compatibility: Sunday might be stored as 0 in old data.
			dayCondition = "(open_times.day_of_week = ? OR open_times.day_of_week = 0)"
		}

		if *filters.isOpen {
			query = query.Where(fmt.Sprintf(`
				EXISTS (
					SELECT 1 FROM open_times
					WHERE open_times.store_id = stores.store_id
					AND %s
					AND open_times.open IS NOT NULL
					AND open_times.close IS NOT NULL
					AND CAST(open_times.open AS TIME) <= CAST(? AS TIME)
					AND CAST(open_times.close AS TIME) >= CAST(? AS TIME)
					AND open_times.active = true
				)
			`, dayCondition), append(dayConditionArgs, currentTimeStr, currentTimeStr)...)
		} else {
			query = query.Where(fmt.Sprintf(`
				NOT EXISTS (
					SELECT 1 FROM open_times
					WHERE open_times.store_id = stores.store_id
					AND %s
					AND open_times.open IS NOT NULL
					AND open_times.close IS NOT NULL
					AND CAST(open_times.open AS TIME) <= CAST(? AS TIME)
					AND CAST(open_times.close AS TIME) >= CAST(? AS TIME)
					AND open_times.active = true
				)
			`, dayCondition), append(dayConditionArgs, currentTimeStr, currentTimeStr)...)
		}
	}

	// Apply price range filter
	if filters.minPrice != nil || filters.maxPrice != nil {
		query = query.Joins("INNER JOIN menus ON menus.store_id = stores.store_id AND menus.active = true")
		if filters.minPrice != nil && filters.maxPrice != nil {
			query = query.Where("menus.price >= ? AND menus.price <= ?", *filters.minPrice, *filters.maxPrice)
		} else if filters.minPrice != nil {
			query = query.Where("menus.price >= ?", *filters.minPrice)
		} else if filters.maxPrice != nil {
			query = query.Where("menus.price <= ?", *filters.maxPrice)
		}
		query = query.Group("stores.store_id")
	}

	// Apply store_category_id filter
	if len(filters.storeCategoryIDs) > 0 {
		query = query.Joins("INNER JOIN store_category_assignments ON store_category_assignments.store_id = stores.store_id AND store_category_assignments.active = true")
		query = query.Where("store_category_assignments.store_category_id IN ?", filters.storeCategoryIDs)
		if filters.minPrice == nil && filters.maxPrice == nil {
			query = query.Group("stores.store_id")
		}
	}

	// Q: is it correct ? -> keyword: Additional for order history pagination
	if filters.status != nil {
		query = query.Where("orders.status = ?", filters.status)
	}

	return query, nil
}
