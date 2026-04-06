package repository

import (
	"context"
	"errors"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
	"gorm.io/gorm"
)

type AdminRepositoryImpl struct {
	db *gorm.DB
}

func (a *AdminRepositoryImpl) getQueryParser() *utils.QueryParser {
	return utils.NewQueryParser()
}

func NewAdminRepositoryImpl(db *gorm.DB) repository.AdminRepository {
	return &AdminRepositoryImpl{db: db}
}

// Create implements repository.AdminRepository.
func (a *AdminRepositoryImpl) Create(ctx context.Context, admin *entity.Admin) error {
	db := database.GetDB(ctx, a.db)
	admin.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(admin).Error
}

// FindByProfileID implements repository.AdminRepository.
func (a *AdminRepositoryImpl) FindByProfileID(ctx context.Context, profileID uuid.UUID) (*entity.Admin, error) {
	admin := &entity.Admin{}
	db := database.GetDB(ctx, a.db)
	err := db.WithContext(ctx).Preload("Profile").Where("profile_id = ?", profileID).First(admin).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return admin, nil
}

func (a *AdminRepositoryImpl) UpdateFields(ctx context.Context, adminID int64, data map[string]interface{}) error {
	db := database.GetDB(ctx, a.db)
	if data == nil {
		data = make(map[string]interface{})
	}

	temp := entity.Admin{}
	temp.SetUpdatedBy(ctx)
	if temp.UpdatedBy != nil {
		data["updated_by"] = temp.UpdatedBy
	}

	return db.WithContext(ctx).Model(&entity.Admin{AdminID: adminID}).Updates(data).Error
}

// FindAllWithOffsetPagination implements repository.AdminRepository.
func (a *AdminRepositoryImpl) FindAllWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.Admin, int64, error) {
	var rows []*entity.Admin
	var totalCount int64
	db := database.GetDB(ctx, a.db)
	query := db.WithContext(ctx).Unscoped().Model(&entity.Admin{}).Preload("Profile")
	if options.HasQuery() {
		queryParser := a.getQueryParser()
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
	if err := query.Count(&totalCount).Error; err != nil {
		return nil, 0, err
	}
	if options.IsSort() {
		sortBy := *options.GetSortBy()
		sortType := options.GetSortType().String()
		query = query.Order(sortBy + " " + sortType)
	} else {
		query = query.Order("admins.created_at DESC")
	}
	offset := options.GetOffset()
	limit := options.GetSize()
	if err := query.Offset(offset).Limit(limit).Find(&rows).Error; err != nil {
		return nil, 0, err
	}
	return rows, totalCount, nil
}

// FindAllProfileIDs implements repository.AdminRepository.
func (a *AdminRepositoryImpl) FindAllProfileIDs(ctx context.Context) ([]uuid.UUID, error) {
	var ids []uuid.UUID
	db := database.GetDB(ctx, a.db)
	err := db.WithContext(ctx).Model(&entity.Admin{}).Pluck("profile_id", &ids).Error
	if err != nil {
		return nil, err
	}
	return ids, nil
}
