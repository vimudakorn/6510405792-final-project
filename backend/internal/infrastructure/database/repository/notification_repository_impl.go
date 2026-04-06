package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	domainrepo "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"gorm.io/gorm"
)

type NotificationRepositoryImpl struct {
	db *gorm.DB
}

func NewNotificationRepositoryImpl(db *gorm.DB) domainrepo.NotificationRepository {
	return &NotificationRepositoryImpl{db: db}
}

func (r *NotificationRepositoryImpl) Create(ctx context.Context, notification *entity.Notification) error {
	db := database.GetDB(ctx, r.db)
	notification.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(notification).Error
}

func (r *NotificationRepositoryImpl) FindNotificationsWithOffsetPagination(ctx context.Context, profileID uuid.UUID, role *string, options *offset_pagination.PageOptionsDto) ([]*entity.Notification, int64, error) {
	var notifications []*entity.Notification
	var totalCount int64

	db := database.GetDB(ctx, r.db)
	query := db.WithContext(ctx).Model(&entity.Notification{}).
		Where("profile_id = ?", profileID)

	// Apply role filter if provided
	if role != nil && *role != "" {
		query = query.Where("role = ?", *role)
	}

	// Count total records
	countQuery := db.WithContext(ctx).Model(&entity.Notification{}).
		Where("profile_id = ?", profileID)
	if role != nil && *role != "" {
		countQuery = countQuery.Where("role = ?", *role)
	}

	if err := countQuery.Count(&totalCount).Error; err != nil {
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
	if err := query.Find(&notifications).Error; err != nil {
		return nil, 0, err
	}

	return notifications, totalCount, nil
}

func (r *NotificationRepositoryImpl) CountUnreadByProfile(ctx context.Context, profileID uuid.UUID) (user, store, rider, admin int64, err error) {
	db := database.GetDB(ctx, r.db)

	countForRole := func(role string) (int64, error) {
		var count int64
		if err := db.WithContext(ctx).
			Model(&entity.Notification{}).
			Where("profile_id = ? AND role = ? AND is_read = ?", profileID, role, false).
			Count(&count).Error; err != nil {
			return 0, err
		}
		return count, nil
	}

	if user, err = countForRole("user"); err != nil {
		return
	}
	if store, err = countForRole("store"); err != nil {
		return
	}
	if rider, err = countForRole("rider"); err != nil {
		return
	}
	if admin, err = countForRole("admin"); err != nil {
		return
	}
	return
}

func (r *NotificationRepositoryImpl) MarkRead(ctx context.Context, notificationID int64, profileID uuid.UUID) error {
	db := database.GetDB(ctx, r.db)
	return db.WithContext(ctx).
		Model(&entity.Notification{}).
		Where("notification_id = ? AND profile_id = ?", notificationID, profileID).
		Update("is_read", true).Error
}

func (r *NotificationRepositoryImpl) MarkAllRead(ctx context.Context, profileID uuid.UUID, role *string) error {
	db := database.GetDB(ctx, r.db)
	query := db.WithContext(ctx).
		Model(&entity.Notification{}).
		Where("profile_id = ?", profileID)
	if role != nil && *role != "" {
		query = query.Where("role = ?", *role)
	}
	return query.Update("is_read", true).Error
}
