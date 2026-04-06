package usecase

import (
	"context"
	"encoding/json"
	"fmt"
	"log/slog"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type NotificationUsecaseImpl struct {
	repo      repository.NotificationRepository
	wsService service.WebSocketService
}

func NewNotificationUsecaseImpl(repo repository.NotificationRepository, wsService service.WebSocketService) usecase.NotificationUsecase {
	return &NotificationUsecaseImpl{
		repo:      repo,
		wsService: wsService,
	}
}

func (n *NotificationUsecaseImpl) FindNotificationPagination(ctx context.Context, req *model.FindNotificationPaginationRequest) (*model.FindNotificationPaginationResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	var notifications []*entity.Notification
	var totalCount int64

	// Execute pagination based on type
	if req.IsOffsetPagination() {
		notifications, totalCount, err = n.repo.FindNotificationsWithOffsetPagination(ctx, profileID, req.Role, req.GetOffsetOptions())
	} else {
		return nil, exceptions.NewBadRequestError("Invalid pagination type")
	}

	if err != nil {
		slog.Error("Error finding notifications with pagination", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	// Get unread counts
	user, store, rider, admin, err := n.repo.CountUnreadByProfile(ctx, profileID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	totalUnread := user + store + rider + admin

	// Convert entities to response models
	items := make([]model.NotificationItemResponse, len(notifications))
	for i, notif := range notifications {
		items[i] = n.toItemResponse(notif)
	}

	// Create response with universal pagination
	response := &model.FindNotificationPaginationResponse{
		Notifications: items,
		Unread:        totalUnread,
	}

	if req.IsOffsetPagination() {
		// Create offset pagination metadata
		offsetPagination := offset_pagination.NewOffsetPaginationDto(
			int(totalCount),
			req.GetOffsetOptions(),
		)

		response.Pagination = offsetPagination
	}

	return response, nil
}

func (n *NotificationUsecaseImpl) MarkRead(ctx context.Context, notificationID int64) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	if err := n.repo.MarkRead(ctx, notificationID, profileID); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	// Push updated counts
	n.pushCounts(ctx, profileID)
	return nil
}

func (n *NotificationUsecaseImpl) MarkAllRead(ctx context.Context, role *string) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	if err := n.repo.MarkAllRead(ctx, profileID, role); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	// Push updated counts
	n.pushCounts(ctx, profileID)
	return nil
}

func (n *NotificationUsecaseImpl) GetUnreadCounts(ctx context.Context) (*model.OverallNotificationResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	user, store, rider, admin, err := n.repo.CountUnreadByProfile(ctx, profileID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	total := user + store + rider + admin

	return &model.OverallNotificationResponse{
		UserNotification:  model.NotificationCountResponse{Unread: user},
		StoreNotification: model.NotificationCountResponse{Unread: store},
		RiderNotification: model.NotificationCountResponse{Unread: rider},
		AdminNotification: model.NotificationCountResponse{Unread: admin},
		TotalUnread:       total,
	}, nil
}

func (n *NotificationUsecaseImpl) CreateNotification(ctx context.Context, input *model.NotificationCreateInput) error {
	if input == nil {
		return exceptions.NewBadRequestError("notification input is required")
	}

	notif := &entity.Notification{
		ProfileID: input.ProfileID,
		Role:      input.Role,
		Type:      input.Type,
		Title:     input.Title,
		Body:      input.Body,
		Route:     input.Route,
	}

	if input.Params != nil {
		if b, err := json.Marshal(input.Params); err == nil {
			notif.Params = b
		}
	}
	if input.Query != nil {
		if b, err := json.Marshal(input.Query); err == nil {
			notif.Query = b
		}
	}
	if input.Data != nil {
		if b, err := json.Marshal(input.Data); err == nil {
			notif.Data = b
		}
	}

	if err := n.repo.Create(ctx, notif); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	// Push WS notification and counts
	if n.wsService != nil {
		item := n.toItemResponse(notif)
		n.wsService.SendToProfile(input.ProfileID, constants.EventNotificationPush, item)
		n.pushCounts(ctx, input.ProfileID)
	}

	return nil
}

func (n *NotificationUsecaseImpl) toItemResponse(notif *entity.Notification) model.NotificationItemResponse {
	resp := model.NotificationItemResponse{
		NotificationID: "",
		Title:          notif.Title,
		Body:           notif.Body,
		Type:           notif.Type,
		Role:           notif.Role,
		IsRead:         notif.IsRead,
		CreatedAt:      notif.CreatedAt.Format(time.RFC3339),
		Route:          notif.Route,
	}
	if notif.NotificationID != 0 {
		resp.NotificationID = fmt.Sprintf("%d", notif.NotificationID)
	}

	// Decode JSON fields into maps
	decode := func(data []byte) map[string]interface{} {
		if len(data) == 0 {
			return nil
		}
		var m map[string]interface{}
		if err := json.Unmarshal(data, &m); err == nil {
			return m
		}
		return nil
	}

	params := decode(notif.Params)
	if len(params) > 0 {
		resp.Params = mapString(params)
	}
	query := decode(notif.Query)
	if len(query) > 0 {
		resp.Query = mapString(query)
	}
	resp.Data = decode(notif.Data)
	return resp
}

func mapString(m map[string]interface{}) map[string]string {
	if m == nil {
		return nil
	}
	out := make(map[string]string)
	for k, v := range m {
		if s, ok := v.(string); ok {
			out[k] = s
		}
	}
	if len(out) == 0 {
		return nil
	}
	return out
}

func (n *NotificationUsecaseImpl) pushCounts(ctx context.Context, profileID uuid.UUID) {
	if n.wsService == nil {
		return
	}
	// Build a context with profile for reuse
	ctxWithProfile := context.WithValue(ctx, constants.ProfileIDLocalKey, profileID)
	counts, err := n.GetUnreadCounts(ctxWithProfile)
	if err != nil {
		return
	}
	n.wsService.SendToProfile(profileID, constants.EventNotificationCounts, counts)
}
