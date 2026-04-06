package repository

import (
	"context"
	"errors"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
	"gorm.io/gorm"
)

type ProfileRepositoryImpl struct {
	db *gorm.DB
}

func NewProfileRepository(db *gorm.DB) repository.ProfileRepository {
	return &ProfileRepositoryImpl{db: db}
}

// FindByEmail implements repository.ProfileRepository.
func (p *ProfileRepositoryImpl) FindByEmail(ctx context.Context, email string) (*entity.Profile, error) {
	var profile entity.Profile
	db := database.GetDB(ctx, p.db)
	err := db.WithContext(ctx).Where("email = ?", email).First(&profile).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return &profile, nil
}

// FindByProfileID implements repository.ProfileRepository.
func (p *ProfileRepositoryImpl) FindByProfileID(ctx context.Context, profileID uuid.UUID) (*entity.Profile, error) {
	var profile entity.Profile
	db := database.GetDB(ctx, p.db)
	err := db.WithContext(ctx).
		Preload("User").
		Where("profile_id = ?", profileID).
		First(&profile).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, nil
		}
		return nil, err
	}
	return &profile, nil
}


// Create implements repository.ProfileRepository.
func (p *ProfileRepositoryImpl) Create(ctx context.Context, profile *entity.Profile) error {
	db := database.GetDB(ctx, p.db)
	profile.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(profile).Error
}

// Update implements repository.ProfileRepository.
func (p *ProfileRepositoryImpl) Update(ctx context.Context, profile *entity.Profile) error {
	db := database.GetDB(ctx, p.db)
	profile.SetUpdatedBy(ctx)

	result := db.WithContext(ctx).Model(profile).
		Where("profile_id = ? AND version = ?", profile.ProfileID, profile.Version).
		Save(profile)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}

	return nil
}

func (p *ProfileRepositoryImpl) ListActiveProfiles(ctx context.Context) ([]*entity.Profile, error) {
	profiles := []*entity.Profile{}
	db := database.GetDB(ctx, p.db)
	if err := db.WithContext(ctx).
		Model(&entity.Profile{}).
		Where("profiles.active = ?", true).
		Find(&profiles).Error; err != nil {
		return nil, err
	}
	return profiles, nil
}

// FindProfileIDsWithExpiredBan implements repository.ProfileRepository.
func (p *ProfileRepositoryImpl) FindProfileIDsWithExpiredBan(ctx context.Context) ([]uuid.UUID, error) {
	db := database.GetDB(ctx, p.db)
	now := time.Now().UTC()
	var ids []uuid.UUID
	err := db.WithContext(ctx).Model(&entity.Profile{}).
		Where("banned_until IS NOT NULL AND banned_until < ? AND ban_occurrence_index != ?", now, types.BehaviorBanOccurrencePermanent).
		Pluck("profile_id", &ids).Error
	return ids, err
}
