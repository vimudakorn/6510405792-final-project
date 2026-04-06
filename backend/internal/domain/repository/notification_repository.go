package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
)

type NotificationRepository interface {
	Create(ctx context.Context, notification *entity.Notification) error
	FindNotificationsWithOffsetPagination(ctx context.Context, profileID uuid.UUID, role *string, options *offset_pagination.PageOptionsDto) ([]*entity.Notification, int64, error)
	CountUnreadByProfile(ctx context.Context, profileID uuid.UUID) (user, store, rider, admin int64, err error)
	MarkRead(ctx context.Context, notificationID int64, profileID uuid.UUID) error
	MarkAllRead(ctx context.Context, profileID uuid.UUID, role *string) error
}
