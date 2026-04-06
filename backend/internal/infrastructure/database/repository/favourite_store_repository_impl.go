package repository

import (
	"context"
	"errors"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
	"gorm.io/gorm"
)

type FavouriteStoreRepositoryImpl struct {
	db *gorm.DB
}

func (ur *FavouriteStoreRepositoryImpl) getQueryParser() *utils.QueryParser {
	return utils.NewQueryParser()
}

func NewFavouriteStoreRepositoryImpl(db *gorm.DB) repository.FavouriteStoreRepository {
	return &FavouriteStoreRepositoryImpl{db: db}
}

// CreateOwnFavouriteStore implements repository.FavouriteStoreRepository.
func (f *FavouriteStoreRepositoryImpl) CreateOwnFavouriteStore(ctx context.Context, favStore *entity.FavouriteStore) error {
	db := database.GetDB(ctx, f.db)
	favStore.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(favStore).Error
}

// FindFavouriteByProfileIDAndStoreID implements repository.FavouriteStoreRepository.
func (f *FavouriteStoreRepositoryImpl) FindFavouriteByProfileIDAndStoreID(ctx context.Context, profileID uuid.UUID, storeID int64) (*entity.FavouriteStore, error) {
	favStore := &entity.FavouriteStore{}
	db := database.GetDB(ctx, f.db)
	err := db.WithContext(ctx).Preload("Store").Preload("Profile").Where("profile_id = ? AND store_id = ?", profileID, storeID).First(favStore).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return favStore, nil
}

func (f *FavouriteStoreRepositoryImpl) FindFavouriteStoresMinimalByProfileID(ctx context.Context, profileID uuid.UUID) ([]model.FavouriteStoreListItem, error) {
	favouriteStores := []model.FavouriteStoreListItem{}
	db := database.GetDB(ctx, f.db)

	err := db.WithContext(ctx).
		Table("favourite_stores").
		Joins("JOIN stores ON stores.store_id = favourite_stores.store_id").
		Where("favourite_stores.profile_id = ? AND favourite_stores.active = ?", profileID, true).
		Select("stores.store_id AS store_id, stores.store_name AS store_name").
		Order("favourite_stores.created_at DESC").
		Find(&favouriteStores).Error
	if err != nil {
		return nil, err
	}

	return favouriteStores, nil
}

// FindFavouriteStoresWithOffsetPagination implements repository.FavouriteStoreRepository.
func (f *FavouriteStoreRepositoryImpl) FindFavouriteStoresWithOffsetPagination(ctx context.Context, profileID uuid.UUID, options *offset_pagination.PageOptionsDto) ([]*entity.FavouriteStore, int64, error) {
	favouriteStores := []*entity.FavouriteStore{}
	var totalCount int64

	// Build base query with user profile join and preload
	db := database.GetDB(ctx, f.db)
	query := db.WithContext(ctx).Preload("Store").Preload("Store.OpenTime").Preload("Store.StoreCategoryAssignment").Model(&entity.FavouriteStore{}).
		Where("favourite_stores.profile_id = ? AND favourite_stores.active = ?", profileID, true)

	// Apply search filter if provided
	if options.HasQuery() {
		queryParser := f.getQueryParser()
		groups, err := queryParser.ParseQuery(*options.GetQuery())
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

	// Count total records
	if err := query.Count(&totalCount).Error; err != nil {
		return nil, 0, err
	}

	// Keep favorite ordering stable by latest favorite first.
	query = query.Order("favourite_stores.created_at DESC")

	// Apply pagination
	offset := options.GetOffset()
	limit := options.GetSize()
	query = query.Offset(offset).Limit(limit)

	// Execute query
	if err := query.Find(&favouriteStores).Error; err != nil {
		return nil, 0, err
	}

	return favouriteStores, totalCount, nil
}

// Delete implements repository.FavouriteStoreRepository.
func (f *FavouriteStoreRepositoryImpl) Delete(ctx context.Context, favoriteStoreID int64) error {
	db := database.GetDB(ctx, f.db)
	return db.WithContext(ctx).Unscoped().Where("favourite_store_id = ?", favoriteStoreID).Delete(&entity.FavouriteStore{}).Error
}
