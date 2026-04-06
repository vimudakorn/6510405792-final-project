package repository

import (
	"context"
	"errors"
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

type RiderRepositoryImpl struct {
	db *gorm.DB
}

func (r *RiderRepositoryImpl) getQueryParser() *utils.QueryParser {
	return utils.NewQueryParser()
}

func NewRiderRepositoryImpl(db *gorm.DB) repository.RiderRepository {
	return &RiderRepositoryImpl{db: db}
}

// FindByProfileID implements repository.RiderRepository.
func (r *RiderRepositoryImpl) FindByProfileID(ctx context.Context, profileID uuid.UUID) (*entity.Rider, error) {
	rider := &entity.Rider{}
	db := database.GetDB(ctx, r.db)
	err := db.WithContext(ctx).Preload("Profile").Where("profile_id = ?", profileID).First(rider).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return rider, nil
}

// FindByID implements repository.RiderRepository.
func (r *RiderRepositoryImpl) FindByID(ctx context.Context, riderID int64) (*entity.Rider, error) {
	rider := &entity.Rider{}
	db := database.GetDB(ctx, r.db)
	err := db.WithContext(ctx).Where("rider_id = ?", riderID).First(rider).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return rider, nil
}

// FindRidersByProfileIDs returns riders whose profile_id is in the slice, excluding banned riders.
func (r *RiderRepositoryImpl) FindRidersByProfileIDs(ctx context.Context, profileIDs []uuid.UUID) ([]*entity.Rider, error) {
	if len(profileIDs) == 0 {
		return nil, nil
	}
	db := database.GetDB(ctx, r.db)
	now := time.Now().UTC()
	var riders []*entity.Rider
	err := db.WithContext(ctx).
		Where("profile_id IN ?", profileIDs).
		Where("(banned_until IS NULL OR banned_until < ?)", now).
		Find(&riders).Error
	if err != nil {
		return nil, err
	}
	return riders, nil
}

// AdminUpdateVerifyStatus implements repository.RiderRepository.
func (r *RiderRepositoryImpl) AdminUpdateVerifyStatus(ctx context.Context, riderID int64, isVerify bool) error {
	db := database.GetDB(ctx, r.db)
	rider := entity.Rider{
		RiderID:  riderID,
		IsVerify: isVerify,
	}
	rider.SetUpdatedBy(ctx)
	return db.WithContext(ctx).Model(&entity.Rider{RiderID: riderID}).Updates(&rider).Error
}

// Create implements repository.RiderRepository.
func (r *RiderRepositoryImpl) Create(ctx context.Context, rider *entity.Rider) error {
	db := database.GetDB(ctx, r.db)
	rider.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(rider).Error
}

func (r *RiderRepositoryImpl) UpdateFields(ctx context.Context, riderID int64, data map[string]interface{}) error {
	db := database.GetDB(ctx, r.db)
	if data == nil {
		data = make(map[string]interface{})
	}

	temp := entity.Rider{}
	temp.SetUpdatedBy(ctx)
	if temp.UpdatedBy != nil {
		data["updated_by"] = temp.UpdatedBy
	}

	return db.WithContext(ctx).Model(&entity.Rider{RiderID: riderID}).Updates(data).Error
}

// FindRiderIDsWithExpiredBan implements repository.RiderRepository.
func (r *RiderRepositoryImpl) FindRiderIDsWithExpiredBan(ctx context.Context) ([]int64, error) {
	db := database.GetDB(ctx, r.db)
	now := time.Now().UTC()
	var ids []int64
	err := db.WithContext(ctx).Model(&entity.Rider{}).
		Where("banned_until IS NOT NULL AND banned_until < ? AND ban_occurrence_index != ?", now, types.BehaviorBanOccurrencePermanent).
		Pluck("rider_id", &ids).Error
	return ids, err
}

// FindAllWithOffsetPagination implements repository.RiderRepository.
func (r *RiderRepositoryImpl) FindAllWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.Rider, int64, error) {
	var rows []*entity.Rider
	var totalCount int64
	db := database.GetDB(ctx, r.db)
	query := db.WithContext(ctx).Unscoped().Model(&entity.Rider{}).Preload("Profile")
	if options.HasQuery() {
		queryParser := r.getQueryParser()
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
		query = query.Order("riders.created_at DESC")
	}
	offset := options.GetOffset()
	limit := options.GetSize()
	if err := query.Offset(offset).Limit(limit).Find(&rows).Error; err != nil {
		return nil, 0, err
	}
	return rows, totalCount, nil
}
