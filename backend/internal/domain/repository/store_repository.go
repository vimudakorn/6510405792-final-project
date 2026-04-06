package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
)

type StoreRepository interface {
	Create(ctx context.Context, store *entity.Store) error
	Update(ctx context.Context, store *entity.Store) error
	UpdateFields(ctx context.Context, storeID int64, data map[string]interface{}) error
	AdminUpdateVerifyStatus(ctx context.Context, storeID int64, isVerify bool) error
	FindStoreByStoreID(ctx context.Context, storeID int64) (*entity.Store, error)
	FindStoresByStoreIDs(ctx context.Context, storeIDs []int64) ([]*entity.Store, error)
	FindStoreByProfileID(ctx context.Context, profileID uuid.UUID) (*entity.Store, error)
	FindStoresWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.Store, int64, error)
	// FindAllStoresAdminOffsetPagination lists all stores for admin (any verify state, includes soft-deleted via Unscoped).
	FindAllStoresAdminOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.Store, int64, error)
	// FindStoresWithOffsetPaginationAndLocation returns stores with pagination, sorted by distance from (lat, long).
	// Returns stores, distance map (storeID -> distance in km), and totalCount.
	// When radiusKm is nil, uses default 200km for bounding box but doesn't filter by distance.
	// When radiusKm is provided, filters stores within that radius.
	FindStoresWithOffsetPaginationAndLocation(ctx context.Context, options *offset_pagination.PageOptionsDto, lat, long float64, radiusKm *float64) ([]*entity.Store, map[int64]float64, int64, error)
	Delete(ctx context.Context, storeID int64) error
	SoftDelete(ctx context.Context, storeID int64) error
	AddReviewCount(ctx context.Context, storeID int64) error
	// Export/reporting
	ListActiveStores(ctx context.Context) ([]*entity.Store, error)
	// ListActiveStoresWithinRadius returns active stores within radiusKm of (lat, long). Distance is computed in the repo.
	ListActiveStoresWithinRadius(ctx context.Context, lat, long, radiusKm float64) ([]*entity.Store, error)
	// ListActiveStoresNearestFirst returns up to limit active stores ordered by distance from (lat, long) ASC (nearest first). No radius filter.
	ListActiveStoresNearestFirst(ctx context.Context, lat, long float64, limit int) ([]*entity.Store, error)
	// ListActiveStoresNearestFirstWithRadius returns up to limit active stores within radiusKm of (lat, long), ordered by distance ASC (nearest first).
	ListActiveStoresNearestFirstWithRadius(ctx context.Context, lat, long, radiusKm float64, limit int) ([]*entity.Store, error)
	// FindStoreIDsWithExpiredBan returns store IDs where banned_until < now, banned_until is not null, and ban_occurrence_index != 9.
	FindStoreIDsWithExpiredBan(ctx context.Context) ([]int64, error)
}
