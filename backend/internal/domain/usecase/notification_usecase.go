package usecase

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type NotificationUsecase interface {
	FindNotificationPagination(ctx context.Context, req *model.FindNotificationPaginationRequest) (*model.FindNotificationPaginationResponse, error)
	MarkRead(ctx context.Context, notificationID int64) error
	MarkAllRead(ctx context.Context, role *string) error
	GetUnreadCounts(ctx context.Context) (*model.OverallNotificationResponse, error)
	CreateNotification(ctx context.Context, input *model.NotificationCreateInput) error
}
