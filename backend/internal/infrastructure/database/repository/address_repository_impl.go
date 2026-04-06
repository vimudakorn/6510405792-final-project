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

type AddressRepositoryImpl struct {
	db *gorm.DB
}

// getQueryParser returns a configured query parser for user queries
func (ur *AddressRepositoryImpl) getQueryParser() *utils.QueryParser {
	return utils.NewQueryParser()
}

func NewAddressRepositoryImpl(db *gorm.DB) repository.AddressRepository {
	return &AddressRepositoryImpl{db: db}
}

// Create implements repository.AddressRepository.
func (a *AddressRepositoryImpl) Create(ctx context.Context, address *entity.Address) error {
	db := database.GetDB(ctx, a.db)
	address.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(address).Error
}

// Update implements repository.AddressRepository.
func (a *AddressRepositoryImpl) Update(ctx context.Context, address *entity.Address) error {
	db := database.GetDB(ctx, a.db)
	address.SetUpdatedBy(ctx)
	result := db.WithContext(ctx).Model(address).
		Where("address_id = ? AND version = ?", address.AddressID, address.Version).
		Save(address)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}

	return nil
}

// FindAddressByAddressID implements repository.AddressRepository.
func (a *AddressRepositoryImpl) FindAddressByAddressIDAndProfileID(ctx context.Context, addressID int64, profileID uuid.UUID) (*entity.Address, error) {
	address := &entity.Address{}

	db := database.GetDB(ctx, a.db)
	err := db.WithContext(ctx).Where("address_id = ? AND profile_id = ?", addressID, profileID).First(address).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return address, nil
}

// FindAddressesByProfileID implements repository.AddressRepository.
func (a *AddressRepositoryImpl) FindAddressesByProfileID(ctx context.Context, profileID uuid.UUID) ([]*entity.Address, error) {
	addresses := []*entity.Address{}
	db := database.GetDB(ctx, a.db)
	err := db.WithContext(ctx).Where("profile_id = ?", profileID).Find(&addresses).Error

	if err != nil {
		return nil, err
	}
	return addresses, nil
}

// FindAddressesByProfileIDWithOffsetPagination returns addresses owned by profileID with pagination.
func (a *AddressRepositoryImpl) FindAddressesByProfileIDWithOffsetPagination(ctx context.Context, profileID uuid.UUID, options *offset_pagination.PageOptionsDto) ([]*entity.Address, int64, error) {
	addresses := []*entity.Address{}
	var totalCount int64

	db := database.GetDB(ctx, a.db)
	query := db.WithContext(ctx).Model(&entity.Address{}).
		Where("addresses.active = ?", true).
		Where("addresses.profile_id = ?", profileID)

	// Apply search filter if provided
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

	// Count total records
	if err := query.Count(&totalCount).Error; err != nil {
		return nil, 0, err
	}

	// Apply sorting if provided
	if options.IsSort() {
		sortBy := *options.GetSortBy()
		sortType := options.GetSortType().String()
		query = query.Order(sortBy + " " + sortType)
	} else {
		query = query.Order("created_at DESC")
	}

	// Apply pagination
	offset := options.GetOffset()
	limit := options.GetSize()
	query = query.Offset(offset).Limit(limit)

	if err := query.Find(&addresses).Error; err != nil {
		return nil, 0, err
	}

	return addresses, totalCount, nil
}

// FindAddressesWithOffsetPagination implements repository.AddressRepository.
func (a *AddressRepositoryImpl) FindAddressesWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.Address, int64, error) {
	addresses := []*entity.Address{}
	var totalCount int64

	// Build base query with user profile join and preload
	db := database.GetDB(ctx, a.db)
	query := db.WithContext(ctx).Model(&entity.Address{}).
		Where("addresses.active = ?", true)

	// Apply search filter if provided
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

	// Count total records
	if err := query.Count(&totalCount).Error; err != nil {
		return nil, 0, err
	}

	// Apply sorting if provided
	if options.IsSort() {
		sortBy := *options.GetSortBy()
		sortType := options.GetSortType().String()
		query = query.Order(sortBy + " " + sortType)
	} else {
		// Default sorting by created_at desc
		query = query.Order("created_at DESC")
	}

	// Apply pagination
	offset := options.GetOffset()
	limit := options.GetSize()
	query = query.Offset(offset).Limit(limit)

	// Execute query
	if err := query.Find(&addresses).Error; err != nil {
		return nil, 0, err
	}

	return addresses, totalCount, nil
}

// FindAddressByAddressID implements repository.AddressRepository.
func (a *AddressRepositoryImpl) FindAddressByAddressID(ctx context.Context, addressID int64) (*entity.Address, error) {
	address := &entity.Address{}
	db := database.GetDB(ctx, a.db)
	// Q: am i need to check active = true? -> if yes: change code in another repo too
	// Q: if we already hard delete -> does it need to check active = true?
	err := db.WithContext(ctx).Where("address_id = ? AND active = true", addressID).First(address).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return address, nil
}

// Delete implements repository.AddressRepository.
func (a *AddressRepositoryImpl) Delete(ctx context.Context, addressID int64) error {
	// Q: i shouldnt hard delete right becase if user order product then rem
	// oh, NOOO it can hard delete because order keep value of address with snapshot not current data -> for case user change data info after order success
	db := database.GetDB(ctx, a.db)
	// hard delete
	return db.WithContext(ctx).Unscoped().Where("address_id = ?", addressID).Delete(&entity.Address{}).Error
}
