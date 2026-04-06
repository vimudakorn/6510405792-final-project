package repository

import (
	"context"
	"errors"
	"strings"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
	"gorm.io/gorm"
)

type UserRepositoryImpl struct {
	db *gorm.DB
}

func (u *UserRepositoryImpl) getQueryParser() *utils.QueryParser {
	return utils.NewQueryParser()
}

func NewUserRepository(db *gorm.DB) repository.UserRepository {
	return &UserRepositoryImpl{db: db}
}

// Update implements repository.UserRepository.
func (u *UserRepositoryImpl) Update(ctx context.Context, user *entity.User) error {
	db := database.GetDB(ctx, u.db)
	user.SetUpdatedBy(ctx)
	result := db.WithContext(ctx).Model(user).
		Where("user_id = ? AND version = ?", user.UserID, user.Version).
		Save(user)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}

	return nil
}

// CreateUser implements repository.UserRepositoryImpl.
func (u *UserRepositoryImpl) CreateUser(ctx context.Context, user *entity.User) error {
	// GetDB will return transaction from context if exists (from txManager.Do)
	// Otherwise it will return the regular db connection
	db := database.GetDB(ctx, u.db)

	// Store profile reference and clear it to prevent GORM from creating it again
	profile := user.Profile
	if profile != nil {
		profile.SetAuditFields(ctx)
		if err := db.WithContext(ctx).Create(profile).Error; err != nil {
			return err
		}
		// Clear Profile field to prevent GORM from trying to create it again
		user.Profile = nil
	}

	user.SetAuditFields(ctx)

	// Create user without Profile association to avoid duplicate creation
	if err := db.WithContext(ctx).Omit("Profile").Create(user).Error; err != nil {
		return err
	}

	return nil
}

// FindByEmail implements repository.UserRepositoryImpl.
func (u *UserRepositoryImpl) FindByEmail(ctx context.Context, email string) (*entity.User, error) {
	user := &entity.User{}
	db := database.GetDB(ctx, u.db)
	err := db.WithContext(ctx).Where("email = ? AND active = ?", email, true).First(user).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return user, nil
}

// Count implements repository.UserRepositoryImpl.
func (u *UserRepositoryImpl) Count() (int64, error) {
	var count int64
	db := database.GetDB(context.Background(), u.db)
	err := db.Model(&entity.User{}).Count(&count).Error
	if err != nil {
		return 0, err
	}
	return count, nil
}

// FindAllWithOffsetPagination implements repository.UserRepository.
// Rows are driven by profiles that have a linked user (INNER JOIN); users without profile_id are omitted.
// Each returned *entity.User has Profile set for downstream mapping.
func (u *UserRepositoryImpl) FindAllWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.User, int64, error) {
	var profiles []*entity.Profile
	var totalCount int64
	db := database.GetDB(ctx, u.db)
	join := "INNER JOIN users ON users.profile_id = profiles.profile_id AND users.deleted_at IS NULL"
	query := db.WithContext(ctx).Model(&entity.Profile{}).Joins(join).Preload("User")
	if options.HasQuery() {
		queryParser := u.getQueryParser()
		groups, err := queryParser.ParseQuery(*options.GetQuery())
		if err != nil {
			return nil, 0, err
		}
		if len(groups) > 0 {
			whereClause, args := queryParser.BuildGORMWhereWithTablePrefix(groups, "users")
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
		if !strings.Contains(sortBy, ".") {
			sortBy = "users." + sortBy
		}
		sortType := options.GetSortType().String()
		query = query.Order(sortBy + " " + sortType)
	} else {
		query = query.Order("users.created_at DESC")
	}
	offset := options.GetOffset()
	limit := options.GetSize()
	if err := query.Offset(offset).Limit(limit).Find(&profiles).Error; err != nil {
		return nil, 0, err
	}
	users := make([]*entity.User, 0, len(profiles))
	for _, p := range profiles {
		if p.User == nil {
			continue
		}
		p.User.Profile = p
		users = append(users, p.User)
	}
	return users, totalCount, nil
}
