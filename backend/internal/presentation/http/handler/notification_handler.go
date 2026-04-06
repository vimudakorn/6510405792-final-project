package handler

import (
	"strconv"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type NotificationHandler struct {
	usecase usecase.NotificationUsecase
}

func NewNotificationHandler(usecase usecase.NotificationUsecase) *NotificationHandler {
	return &NotificationHandler{usecase: usecase}
}

// FindNotificationPagination implements pagination for notifications
func (h *NotificationHandler) FindNotificationPagination(c *fiber.Ctx) error {
	req := &model.FindNotificationPaginationRequest{}
	if role := c.Query("role"); role != "" {
		req.Role = &role
	}
	utils.InitUniversalOffsetPaginationFromQuery(c, &req.UniversalPaginationRequest)

	// Call usecase
	paginationResponse, err := h.usecase.FindNotificationPagination(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}

	// Return response with header, data, pagination structure
	return response.SuccessWithPagination(c, fiber.StatusOK, constants.OperationSuccess, paginationResponse.Notifications, paginationResponse.Pagination)
}

// Mark single notification as read
func (h *NotificationHandler) MarkRead(c *fiber.Ctx) error {
	idStr := c.Params("notification_id")
	id, err := strconv.ParseInt(idStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	if err := h.usecase.MarkRead(c.Context(), id); err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, nil)
}

// Mark all notifications as read (optionally by role)
func (h *NotificationHandler) MarkAllRead(c *fiber.Ctx) error {
	role := c.Query("role")
	var rolePtr *string
	if role != "" {
		rolePtr = &role
	}

	if err := h.usecase.MarkAllRead(c.Context(), rolePtr); err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, nil)
}
