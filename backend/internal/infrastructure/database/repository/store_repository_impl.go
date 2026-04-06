package repository

import (
	"context"
	"errors"
	"fmt"
	"sort"
	"strconv"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
	"gorm.io/gorm"
)

type StoreRepositoryImpl struct {
	db *gorm.DB
}

// getQueryParser returns a configured query parser for user queries
func (ur *StoreRepositoryImpl) getQueryParser() *utils.QueryParser {
	return utils.NewQueryParser()
}

// parseQueryFilters parses query string and extracts special filters
type queryFilters struct {
	regularConditions []string
	isOpen            *bool
	minPrice          *float64
	maxPrice          *float64
	storeCategoryIDs  []int64
	storeTypes        []string // store_type=: "delivery-only" | "pick-up-only" | "both" (both => delivery-only + pick-up-only)

	// Additional for order history pagination
	status *string
}

func NewStoreRepositoryImpl(db *gorm.DB) repository.StoreRepository {
	return StoreRepositoryImpl{db: db}
}

// Create implements repository.StoreRepository.
func (s StoreRepositoryImpl) Create(ctx context.Context, store *entity.Store) error {
	db := database.GetDB(ctx, s.db)
	store.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(store).Error
}

// Update implements repository.StoreRepository.
func (s StoreRepositoryImpl) Update(ctx context.Context, store *entity.Store) error {
	db := database.GetDB(ctx, s.db)
	store.SetUpdatedBy(ctx)

	result := db.WithContext(ctx).Model(store).
		Where("store_id = ? AND version = ?", store.StoreID, store.Version).
		Save(store)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}

	return nil
}

// Update implements repository.StoreRepository.
func (s StoreRepositoryImpl) UpdateFields(ctx context.Context, storeID int64, data map[string]interface{}) error {
	db := database.GetDB(ctx, s.db)
	// Ensure map is not nil
	if data == nil {
		data = make(map[string]interface{})
	}

	// Q: need to update version right
	temp := entity.Store{}
	temp.SetUpdatedBy(ctx)
	if temp.UpdatedBy != nil {
		data["updated_by"] = temp.UpdatedBy
	}
	return db.WithContext(ctx).Model(&entity.Store{StoreID: storeID}).Updates(data).Error
}

// AdminUpdateVerifyStatus implements repository.StoreRepository.
func (s StoreRepositoryImpl) AdminUpdateVerifyStatus(ctx context.Context, storeID int64, isVerify bool) error {
	// Q: need to update version right
	db := database.GetDB(ctx, s.db)
	store := entity.Store{
		StoreID:  storeID,
		IsVerify: isVerify,
	}
	store.SetUpdatedBy(ctx)
	return db.WithContext(ctx).Model(&entity.Store{StoreID: storeID}).Updates(&store).Error
}

// FindByStoreID implements repository.StoreRepository.
func (s StoreRepositoryImpl) FindStoreByStoreID(ctx context.Context, storeID int64) (*entity.Store, error) {
	store := &entity.Store{}
	db := database.GetDB(ctx, s.db)
	err := db.WithContext(ctx).
		Preload("OpenTime").
		Preload("StoreCategoryAssignment.StoreCategory").
		Where("store_id = ?", storeID).
		First(store).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return store, nil
}

// FindStoresByStoreIDs implements repository.StoreRepository.
func (s StoreRepositoryImpl) FindStoresByStoreIDs(ctx context.Context, storeIDs []int64) ([]*entity.Store, error) {
	if len(storeIDs) == 0 {
		return []*entity.Store{}, nil
	}
	stores := []*entity.Store{}
	db := database.GetDB(ctx, s.db)
	err := db.WithContext(ctx).
		Preload("OpenTime").
		Preload("StoreCategoryAssignment").
		Preload("StoreCategoryAssignment.StoreCategory").
		Where("store_id IN ?", storeIDs).
		Find(&stores).Error
	if err != nil {
		return nil, err
	}
	return stores, nil
}

// FindStoreByProfileID implements repository.StoreRepository.
func (s StoreRepositoryImpl) FindStoreByProfileID(ctx context.Context, profileID uuid.UUID) (*entity.Store, error) {
	store := &entity.Store{}
	db := database.GetDB(ctx, s.db)
	err := db.WithContext(ctx).
		Preload("OpenTime").
		Preload("StoreCategoryAssignment.StoreCategory").
		Where("profile_id = ?", profileID).
		First(store).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return store, nil
}

// FindStoresWithOffsetPagination implements repository.StoreRepository.
func (s StoreRepositoryImpl) FindStoresWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.Store, int64, error) {
	stores := []*entity.Store{}
	var totalCount int64

	db := database.GetDB(ctx, s.db)
	query := db.WithContext(ctx).Preload("OpenTime").Preload("StoreCategoryAssignment").Model(&entity.Store{}).
		Where("stores.active = ?", true).
		Where("stores.is_verify = ?", true)

	// Parse and apply filters
	var filters *queryFilters
	if options.HasQuery() {
		var err error
		filters, err = s.parseQueryFilters(*options.GetQuery())
		if err != nil {
			return nil, 0, err
		}
		query, err = s.applyFilters(query, filters, false)
		if err != nil {
			return nil, 0, err
		}
	}

	// Count total records
	countQuery := db.WithContext(ctx).Model(&entity.Store{}).Where("stores.active = ?", true).Where("stores.is_verify = ?", true)
	if filters != nil {
		var err error
		countQuery, err = s.applyFilters(countQuery, filters, true)
		if err != nil {
			return nil, 0, err
		}
	}

	// Count with DISTINCT if we have joins
	if filters != nil && (filters.minPrice != nil || filters.maxPrice != nil || len(filters.storeCategoryIDs) > 0) {
		var countResult []struct {
			Count int64
		}
		if err := countQuery.Select("COUNT(DISTINCT stores.store_id) as count").Scan(&countResult).Error; err != nil {
			// If column doesn't exist, return empty result instead of error
			if s.isColumnNotFoundError(err) {
				return []*entity.Store{}, 0, nil
			}
			return nil, 0, err
		}
		if len(countResult) > 0 {
			totalCount = countResult[0].Count
		}
	} else {
		if err := countQuery.Count(&totalCount).Error; err != nil {
			// If column doesn't exist, return empty result instead of error
			if s.isColumnNotFoundError(err) {
				return []*entity.Store{}, 0, nil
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
		query = query.Order("stores.created_at DESC")
	}

	// Apply pagination
	offset := options.GetOffset()
	limit := options.GetSize()
	query = query.Offset(offset).Limit(limit)

	// Execute query
	if err := query.Find(&stores).Error; err != nil {
		// If column doesn't exist, return empty result instead of error
		if s.isColumnNotFoundError(err) {
			return []*entity.Store{}, 0, nil
		}
		return nil, 0, err
	}

	return stores, totalCount, nil
}

// FindAllStoresAdminOffsetPagination implements repository.StoreRepository.
func (s StoreRepositoryImpl) FindAllStoresAdminOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.Store, int64, error) {
	stores := []*entity.Store{}
	var totalCount int64
	db := database.GetDB(ctx, s.db)
	query := db.WithContext(ctx).Unscoped().
		Preload("OpenTime").
		Preload("StoreCategoryAssignment.StoreCategory").
		Preload("Profile").
		Model(&entity.Store{})
	if options.HasQuery() {
		queryParser := s.getQueryParser()
		normalized := strings.ReplaceAll(*options.GetQuery(), "is_verified", "is_verify")
		groups, err := queryParser.ParseQuery(normalized)
		if err != nil {
			return nil, 0, err
		}
		if len(groups) > 0 {
			whereClause, args := queryParser.BuildGORMWhere(groups)
			if whereClause != "" {
				query = query.Where(whereClause, args...)
			}
		}
	}
	if err := query.Count(&totalCount).Error; err != nil {
		return nil, 0, err
	}
	if options.IsSort() {
		sortBy := *options.GetSortBy()
		sortType := options.GetSortType().String()
		query = query.Order(sortBy + " " + sortType)
	} else {
		query = query.Order("stores.created_at DESC")
	}
	offset := options.GetOffset()
	limit := options.GetSize()
	if err := query.Offset(offset).Limit(limit).Find(&stores).Error; err != nil {
		return nil, 0, err
	}
	return stores, totalCount, nil
}

// isColumnNotFoundError checks if the error is a PostgreSQL column not found error
func (s *StoreRepositoryImpl) isColumnNotFoundError(err error) bool {
	if err == nil {
		return false
	}
	errStr := strings.ToLower(err.Error())
	// Check for PostgreSQL column not found errors
	return strings.Contains(errStr, "column") &&
		(strings.Contains(errStr, "does not exist") ||
			strings.Contains(errStr, "sqlstate 42703"))
}

// Delete implements repository.StoreRepository.
func (s StoreRepositoryImpl) Delete(ctx context.Context, storeID int64) error {
	db := database.GetDB(ctx, s.db)

	updateData := map[string]interface{}{
		"deleted_at": time.Now(),
	}

	// Set deleted_by from context if available
	store := entity.Store{}
	store.SetDeletedBy(ctx)
	if store.DeletedBy != nil {
		updateData["deleted_by"] = store.DeletedBy
	}

	return db.WithContext(ctx).Model(&entity.Store{StoreID: storeID}).
		Where("store_id = ? AND deleted_at IS NULL", storeID).
		Updates(updateData).Error
}

// Delete implements repository.StoreRepository.
func (s StoreRepositoryImpl) SoftDelete(ctx context.Context, storeID int64) error {
	db := database.GetDB(ctx, s.db)

	updateData := map[string]interface{}{
		"deleted_at": time.Now(),
	}

	// Set deleted_by from context if available
	store := entity.Store{}
	store.SetDeletedBy(ctx)
	if store.DeletedBy != nil {
		updateData["deleted_by"] = store.DeletedBy
	}

	return db.WithContext(ctx).Model(&entity.Store{StoreID: storeID}).
		Where("store_id = ? AND deleted_at IS NULL", storeID).
		Updates(updateData).Error
}

func (s *StoreRepositoryImpl) parseQueryFilters(queryStr string) (*queryFilters, error) {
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
		case strings.HasPrefix(condition, "store_type="):
			value := strings.TrimSpace(strings.TrimPrefix(condition, "store_type="))
			if value == "" {
				break
			}
			// delivery-only => (delivery-only, both); pick-up-only => (pick-up-only, both); both => all three
			for _, v := range strings.Split(value, "|") {
				v = strings.TrimSpace(v)
				if v == "" {
					continue
				}
				switch {
				case strings.EqualFold(v, string(types.StoreTypeBoth)):
					filters.storeTypes = append(filters.storeTypes, string(types.StoreTypeDelivery), string(types.StoreTypePickup), string(types.StoreTypeBoth))
				case strings.EqualFold(v, string(types.StoreTypeDelivery)):
					filters.storeTypes = append(filters.storeTypes, string(types.StoreTypeDelivery), string(types.StoreTypeBoth))
				case strings.EqualFold(v, string(types.StoreTypePickup)):
					filters.storeTypes = append(filters.storeTypes, string(types.StoreTypePickup), string(types.StoreTypeBoth))
				}
			}
		default:
			filters.regularConditions = append(filters.regularConditions, condition)
		}
	}

	return filters, nil
}

// applyFilters applies all filters to a query and returns the modified query.
// omitGroup: when true, skips GROUP BY on stores.store_id (use for COUNT(DISTINCT stores.store_id);
// with GROUP BY per store, Scan would return one row per store each with count=1).
func (s *StoreRepositoryImpl) applyFilters(query *gorm.DB, filters *queryFilters, omitGroup bool) (*gorm.DB, error) {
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
		if !omitGroup {
			query = query.Group("stores.store_id")
		}
	}

	// Apply store_category_id filter
	if len(filters.storeCategoryIDs) > 0 {
		query = query.Joins("INNER JOIN store_category_assignments ON store_category_assignments.store_id = stores.store_id AND store_category_assignments.active = true")
		query = query.Where("store_category_assignments.store_category_id IN ?", filters.storeCategoryIDs)
		if !omitGroup && filters.minPrice == nil && filters.maxPrice == nil {
			query = query.Group("stores.store_id")
		}
	}

	// Apply store_type filter (both => delivery-only + pick-up-only)
	if len(filters.storeTypes) > 0 {
		query = query.Where("stores.store_type IN ?", filters.storeTypes)
	}

	return query, nil
}

// AddReviewCount implements repository.StoreRepository.
func (ur StoreRepositoryImpl) AddReviewCount(ctx context.Context, storeID int64) error {
	db := database.GetDB(ctx, ur.db)

	result := db.WithContext(ctx).
		Model(&entity.Store{}).
		Where("store_id = ?", storeID).
		UpdateColumn("review_count", gorm.Expr("review_count + 1"))

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound
	}

	return nil
}

func (ur StoreRepositoryImpl) ListActiveStores(ctx context.Context) ([]*entity.Store, error) {
	stores := []*entity.Store{}
	db := database.GetDB(ctx, ur.db)
	if err := db.WithContext(ctx).
		Model(&entity.Store{}).
		Where("stores.active = ?", true).
		Find(&stores).Error; err != nil {
		return nil, err
	}
	return stores, nil
}

// ListActiveStoresWithinRadius returns active stores within radiusKm of (lat, long). Distance is computed in the DB query so index on (latitude, longitude) can be used via bounding-box filter.
func (ur StoreRepositoryImpl) ListActiveStoresWithinRadius(ctx context.Context, lat, long, radiusKm float64) ([]*entity.Store, error) {
	deltaLat, deltaLong := utils.BoundingBoxDeltas(lat, radiusKm)
	// Bounding box uses index; Haversine in SQL filters exactly.
	q := `
SELECT * FROM stores
WHERE active = ?
  AND is_verify = ?
  AND deleted_at IS NULL
  AND latitude BETWEEN ? AND ?
  AND longitude BETWEEN ? AND ?
  AND ` + utils.HaversineDistanceExprPG("latitude", "longitude") + ` <= ?`
	db := database.GetDB(ctx, ur.db)
	var stores []*entity.Store
	err := db.WithContext(ctx).Raw(q,
		true,
		true,
		lat-deltaLat, lat+deltaLat,
		long-deltaLong, long+deltaLong,
		lat, lat, lat, long, long, // Haversine first sqrt
		lat, lat, lat, long, long, // Haversine second sqrt
		radiusKm,
	).Scan(&stores).Error
	if err != nil {
		return nil, err
	}
	return stores, nil
}

// ListActiveStoresNearestFirst returns up to limit active stores ordered by distance from (lat, long) ASC (nearest first). No radius filter.
func (ur StoreRepositoryImpl) ListActiveStoresNearestFirst(ctx context.Context, lat, long float64, limit int) ([]*entity.Store, error) {
	db := database.GetDB(ctx, ur.db)
	const (
		latMinWorld, latMaxWorld   = -90.0, 90.0
		longMinWorld, longMaxWorld = -180.0, 180.0
	)
	distanceExpr := utils.HaversineDistanceExprPG("stores.latitude", "stores.longitude")
	baseQuery := `
SELECT
	stores.store_id,
	` + distanceExpr + ` AS distance
FROM stores
WHERE stores.active = true
  AND stores.is_verify = true
  AND stores.deleted_at IS NULL
  AND stores.latitude BETWEEN ? AND ?
  AND stores.longitude BETWEEN ? AND ?
`
	baseArgs := []interface{}{
		lat, lat, lat, long, long,
		lat, lat, lat, long, long,
		latMinWorld, latMaxWorld,
		longMinWorld, longMaxWorld,
	}
	type storeDistanceRow struct {
		StoreID  int64   `gorm:"column:store_id"`
		Distance float64 `gorm:"column:distance"`
	}
	selectQuery := `
SELECT t.store_id, t.distance
FROM (` + baseQuery + `) AS t
ORDER BY t.distance ASC
LIMIT ?`
	selectArgs := append(append([]interface{}{}, baseArgs...), limit)
	var rows []storeDistanceRow
	if err := db.WithContext(ctx).Raw(selectQuery, selectArgs...).Scan(&rows).Error; err != nil {
		return nil, err
	}
	if len(rows) == 0 {
		return []*entity.Store{}, nil
	}
	storeIDs := make([]int64, 0, len(rows))
	for _, r := range rows {
		storeIDs = append(storeIDs, r.StoreID)
	}
	var stores []*entity.Store
	if err := db.WithContext(ctx).
		Preload("OpenTime").
		Preload("StoreCategoryAssignment.StoreCategory").
		Where("store_id IN ?", storeIDs).
		Find(&stores).Error; err != nil {
		return nil, err
	}
	storeMap := make(map[int64]*entity.Store, len(stores))
	for _, st := range stores {
		storeMap[st.StoreID] = st
	}
	ordered := make([]*entity.Store, 0, len(storeIDs))
	for _, id := range storeIDs {
		if st, ok := storeMap[id]; ok {
			ordered = append(ordered, st)
		}
	}
	return ordered, nil
}

// ListActiveStoresNearestFirstWithRadius returns up to limit active stores within radiusKm of (lat, long), ordered by distance ASC (nearest first).
func (ur StoreRepositoryImpl) ListActiveStoresNearestFirstWithRadius(ctx context.Context, lat, long, radiusKm float64, limit int) ([]*entity.Store, error) {
	db := database.GetDB(ctx, ur.db)
	deltaLat, deltaLong := utils.BoundingBoxDeltas(lat, radiusKm)
	bboxLatMin, bboxLatMax := lat-deltaLat, lat+deltaLat
	bboxLongMin, bboxLongMax := long-deltaLong, long+deltaLong
	distanceExpr := utils.HaversineDistanceExprPG("stores.latitude", "stores.longitude")
	baseQuery := `
SELECT
	stores.store_id,
	` + distanceExpr + ` AS distance
FROM stores
WHERE stores.active = true
  AND stores.is_verify = true
  AND stores.deleted_at IS NULL
  AND stores.latitude BETWEEN ? AND ?
  AND stores.longitude BETWEEN ? AND ?
`
	baseArgs := []interface{}{
		lat, lat, lat, long, long,
		lat, lat, lat, long, long,
		bboxLatMin, bboxLatMax,
		bboxLongMin, bboxLongMax,
	}
	type storeDistanceRow struct {
		StoreID  int64   `gorm:"column:store_id"`
		Distance float64 `gorm:"column:distance"`
	}
	selectQuery := `
SELECT t.store_id, t.distance
FROM (` + baseQuery + `) AS t
WHERE t.distance <= ?
ORDER BY t.distance ASC
LIMIT ?`
	selectArgs := append(append([]interface{}{}, baseArgs...), radiusKm, limit)
	var rows []storeDistanceRow
	if err := db.WithContext(ctx).Raw(selectQuery, selectArgs...).Scan(&rows).Error; err != nil {
		return nil, err
	}
	if len(rows) == 0 {
		return []*entity.Store{}, nil
	}
	storeIDs := make([]int64, 0, len(rows))
	for _, r := range rows {
		storeIDs = append(storeIDs, r.StoreID)
	}
	var stores []*entity.Store
	if err := db.WithContext(ctx).
		Preload("OpenTime").
		Preload("StoreCategoryAssignment.StoreCategory").
		Where("store_id IN ?", storeIDs).
		Find(&stores).Error; err != nil {
		return nil, err
	}
	storeMap := make(map[int64]*entity.Store, len(stores))
	for _, st := range stores {
		storeMap[st.StoreID] = st
	}
	ordered := make([]*entity.Store, 0, len(storeIDs))
	for _, id := range storeIDs {
		if st, ok := storeMap[id]; ok {
			ordered = append(ordered, st)
		}
	}
	return ordered, nil
}

// FindStoresWithOffsetPaginationAndLocation implements repository.StoreRepository.
// - Sorts by distance ASC (nearest first).
// - When options.HasQuery() (q param): applies filters in bbox, then sorts by distance in Go and paginates.
// - radiusKm == nil (and no q): bounding box is full world (-90..90, -180..180).
// - radiusKm != nil && > 0: bounding box and filter by distance <= radiusKm.
// Returns stores (ordered), distance map (store_id -> km), and totalCount.
func (s StoreRepositoryImpl) FindStoresWithOffsetPaginationAndLocation(
	ctx context.Context,
	options *offset_pagination.PageOptionsDto,
	lat, long float64,
	radiusKm *float64,
) ([]*entity.Store, map[int64]float64, int64, error) {
	db := database.GetDB(ctx, s.db)

	// When q (filters) is present: use GORM + applyFilters in bbox, then sort by distance in Go and paginate.
	if options.HasQuery() {
		return s.findStoresWithOffsetPaginationAndLocationWithFilters(ctx, db, options, lat, long, radiusKm)
	}

	// No filters: existing raw SQL path (bbox + distance, no filter).
	const (
		latMinWorld, latMaxWorld   = -90.0, 90.0
		longMinWorld, longMaxWorld = -180.0, 180.0
	)
	var bboxLatMin, bboxLatMax, bboxLongMin, bboxLongMax float64
	if radiusKm != nil && *radiusKm > 0 {
		deltaLat, deltaLong := utils.BoundingBoxDeltas(lat, *radiusKm)
		bboxLatMin, bboxLatMax = lat-deltaLat, lat+deltaLat
		bboxLongMin, bboxLongMax = long-deltaLong, long+deltaLong
	} else {
		bboxLatMin, bboxLatMax = latMinWorld, latMaxWorld
		bboxLongMin, bboxLongMax = longMinWorld, longMaxWorld
	}

	distanceExpr := utils.HaversineDistanceExprPG("stores.latitude", "stores.longitude")
	baseQuery := `
SELECT
	stores.store_id,
	` + distanceExpr + ` AS distance
FROM stores
WHERE stores.active = true
  AND stores.is_verify = true
  AND stores.deleted_at IS NULL
  AND stores.latitude BETWEEN ? AND ?
  AND stores.longitude BETWEEN ? AND ?
`
	baseArgs := []interface{}{
		lat, lat, lat, long, long,
		lat, lat, lat, long, long,
		bboxLatMin, bboxLatMax,
		bboxLongMin, bboxLongMax,
	}
	whereDistance := ""
	var whereDistanceArgs []interface{}
	if radiusKm != nil && *radiusKm > 0 {
		whereDistance = "WHERE t.distance <= ?"
		whereDistanceArgs = []interface{}{*radiusKm}
	}
	countQuery := `SELECT COUNT(*) FROM (` + baseQuery + `) AS t ` + whereDistance
	countArgs := append(append([]interface{}{}, baseArgs...), whereDistanceArgs...)
	var totalCount int64
	if err := db.WithContext(ctx).Raw(countQuery, countArgs...).Scan(&totalCount).Error; err != nil {
		if s.isColumnNotFoundError(err) {
			return []*entity.Store{}, map[int64]float64{}, 0, nil
		}
		return nil, nil, 0, err
	}
	limit := options.GetSize()
	offset := options.GetOffset()
	type storeDistanceRow struct {
		StoreID  int64   `gorm:"column:store_id"`
		Distance float64 `gorm:"column:distance"`
	}
	selectQuery := `
SELECT t.store_id, t.distance
FROM (` + baseQuery + `) AS t
` + whereDistance + `
ORDER BY t.distance ASC
LIMIT ? OFFSET ?`
	selectArgs := append(append([]interface{}{}, baseArgs...), whereDistanceArgs...)
	selectArgs = append(selectArgs, limit, offset)
	var rows []storeDistanceRow
	if err := db.WithContext(ctx).Raw(selectQuery, selectArgs...).Scan(&rows).Error; err != nil {
		if s.isColumnNotFoundError(err) {
			return []*entity.Store{}, map[int64]float64{}, 0, nil
		}
		return nil, nil, 0, err
	}
	if len(rows) == 0 {
		return []*entity.Store{}, map[int64]float64{}, totalCount, nil
	}
	storeIDs := make([]int64, 0, len(rows))
	distanceMap := make(map[int64]float64, len(rows))
	for _, r := range rows {
		storeIDs = append(storeIDs, r.StoreID)
		distanceMap[r.StoreID] = r.Distance
	}
	var stores []*entity.Store
	if err := db.WithContext(ctx).
		Preload("OpenTime").
		Preload("StoreCategoryAssignment.StoreCategory").
		Where("store_id IN ?", storeIDs).
		Find(&stores).Error; err != nil {
		return nil, nil, 0, err
	}
	storeMap := make(map[int64]*entity.Store, len(stores))
	for _, st := range stores {
		storeMap[st.StoreID] = st
	}
	ordered := make([]*entity.Store, 0, len(storeIDs))
	for _, id := range storeIDs {
		if st, ok := storeMap[id]; ok {
			ordered = append(ordered, st)
		}
	}
	return ordered, distanceMap, totalCount, nil
}

// findStoresWithOffsetPaginationAndLocationWithFilters runs when q (filters) is set: bbox + GORM filters, then sort by distance in Go and paginate.
func (s StoreRepositoryImpl) findStoresWithOffsetPaginationAndLocationWithFilters(
	ctx context.Context,
	db *gorm.DB,
	options *offset_pagination.PageOptionsDto,
	lat, long float64,
	radiusKm *float64,
) ([]*entity.Store, map[int64]float64, int64, error) {
	filters, err := s.parseQueryFilters(*options.GetQuery())
	if err != nil {
		return nil, nil, 0, err
	}
	// Use a bounded bbox when filters are present so we don't load the whole world.
	effectiveRadius := constants.DefaultRecommendationRadiusKm
	if radiusKm != nil && *radiusKm > 0 {
		effectiveRadius = *radiusKm
	}
	deltaLat, deltaLong := utils.BoundingBoxDeltas(lat, effectiveRadius)
	bboxLatMin, bboxLatMax := lat-deltaLat, lat+deltaLat
	bboxLongMin, bboxLongMax := long-deltaLong, long+deltaLong

	base := db.WithContext(ctx).Model(&entity.Store{}).
		Where("stores.active = ? AND stores.is_verify = ? AND stores.deleted_at IS NULL", true, true).
		Where("stores.latitude BETWEEN ? AND ? AND stores.longitude BETWEEN ? AND ?", bboxLatMin, bboxLatMax, bboxLongMin, bboxLongMax)
	query, err := s.applyFilters(base, filters, false)
	if err != nil {
		return nil, nil, 0, err
	}

	// Count total (same filters + bbox). Use DISTINCT when filters add joins.
	countQuery := db.WithContext(ctx).Model(&entity.Store{}).
		Where("stores.active = ? AND stores.is_verify = ? AND stores.deleted_at IS NULL", true, true).
		Where("stores.latitude BETWEEN ? AND ? AND stores.longitude BETWEEN ? AND ?", bboxLatMin, bboxLatMax, bboxLongMin, bboxLongMax)
	countQuery, _ = s.applyFilters(countQuery, filters, true)
	var totalCount int64
	if filters.minPrice != nil || filters.maxPrice != nil || len(filters.storeCategoryIDs) > 0 {
		var countResult []struct{ Count int64 }
		if err := countQuery.Select("COUNT(DISTINCT stores.store_id) as count").Scan(&countResult).Error; err != nil {
			if s.isColumnNotFoundError(err) {
				return []*entity.Store{}, map[int64]float64{}, 0, nil
			}
			return nil, nil, 0, err
		}
		if len(countResult) > 0 {
			totalCount = countResult[0].Count
		}
	} else {
		if err := countQuery.Count(&totalCount).Error; err != nil {
			if s.isColumnNotFoundError(err) {
				return []*entity.Store{}, map[int64]float64{}, 0, nil
			}
			return nil, nil, 0, err
		}
	}

	type storeLatLongRow struct {
		StoreID   int64   `gorm:"column:store_id"`
		Latitude  float64 `gorm:"column:latitude"`
		Longitude float64 `gorm:"column:longitude"`
	}
	var rows []storeLatLongRow
	if err := query.Select("stores.store_id, stores.latitude, stores.longitude").Find(&rows).Error; err != nil {
		if s.isColumnNotFoundError(err) {
			return []*entity.Store{}, map[int64]float64{}, 0, nil
		}
		return nil, nil, 0, err
	}
	// Compute distance and sort by distance ASC
	type storeWithDist struct {
		storeID int64
		distKm  float64
	}
	withDist := make([]storeWithDist, 0, len(rows))
	for _, r := range rows {
		d := utils.CalculateDistance(lat, long, r.Latitude, r.Longitude)
		if radiusKm != nil && *radiusKm > 0 && d > *radiusKm {
			continue
		}
		withDist = append(withDist, storeWithDist{storeID: r.StoreID, distKm: d})
	}
	sort.Slice(withDist, func(i, j int) bool { return withDist[i].distKm < withDist[j].distKm })
	limit := options.GetSize()
	offset := options.GetOffset()
	start := offset
	if start > len(withDist) {
		start = len(withDist)
	}
	end := start + limit
	if end > len(withDist) {
		end = len(withDist)
	}
	page := withDist[start:end]
	storeIDs := make([]int64, 0, len(page))
	distanceMap := make(map[int64]float64, len(page))
	for _, p := range page {
		storeIDs = append(storeIDs, p.storeID)
		distanceMap[p.storeID] = p.distKm
	}
	if len(storeIDs) == 0 {
		return []*entity.Store{}, map[int64]float64{}, totalCount, nil
	}
	var stores []*entity.Store
	if err := db.WithContext(ctx).
		Preload("OpenTime").
		Preload("StoreCategoryAssignment.StoreCategory").
		Where("store_id IN ?", storeIDs).
		Find(&stores).Error; err != nil {
		return nil, nil, 0, err
	}
	storeMap := make(map[int64]*entity.Store, len(stores))
	for _, st := range stores {
		storeMap[st.StoreID] = st
	}
	ordered := make([]*entity.Store, 0, len(storeIDs))
	for _, id := range storeIDs {
		if st, ok := storeMap[id]; ok {
			ordered = append(ordered, st)
		}
	}
	return ordered, distanceMap, totalCount, nil
}

// FindStoreIDsWithExpiredBan implements repository.StoreRepository.
func (s StoreRepositoryImpl) FindStoreIDsWithExpiredBan(ctx context.Context) ([]int64, error) {
	db := database.GetDB(ctx, s.db)
	now := time.Now().UTC()
	var ids []int64
	err := db.WithContext(ctx).Model(&entity.Store{}).
		Where("banned_until IS NOT NULL AND banned_until < ? AND ban_occurrence_index != ?", now, types.BehaviorBanOccurrencePermanent).
		Pluck("store_id", &ids).Error
	return ids, err
}
