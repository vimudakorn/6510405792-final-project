package handler

import (
	"strconv"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type OrderHandler struct {
	orderUsecase usecase.OrderUsecase
}

func NewOrderHandler(orderUsecase usecase.OrderUsecase) *OrderHandler {
	return &OrderHandler{orderUsecase: orderUsecase}
}

func (o *OrderHandler) CreateOrder(c *fiber.Ctx) error {
	cartIDStr := c.Params("cart_id")
	cartID, err := strconv.ParseInt(cartIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	req := &model.OrderCreateRequest{
		CartID: cartID,
	}

	orderDetail, err := o.orderUsecase.CreateOrder(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusCreated, constants.MsgOrderCreatedSuccess, orderDetail)
}

// UpdateOrderStatus handles PATCH /v1/order/:order_id/status.
// Optional behavior fields (behavior_event_code, comment, type) apply only when status is canceled; see model.OrderUpdateStatusRequest.
func (o *OrderHandler) UpdateOrderStatus(c *fiber.Ctx) error {
	orderIDStr := c.Params("order_id")
	orderID, err := strconv.ParseInt(orderIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}
	req := &model.OrderUpdateStatusRequest{}
	req.OrderID = orderID
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := o.orderUsecase.UpdateOrderStatus(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusOK, constants.MsgOrderUpdatedSuccess, nil)
}

func (o *OrderHandler) ReportOrderStoreBehavior(c *fiber.Ctx) error {
	orderIDStr := c.Params("order_id")
	orderID, err := strconv.ParseInt(orderIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}
	req := &model.OrderBehaviorReportRequest{OrderID: orderID}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}
	req.OrderID = orderID
	if err := o.orderUsecase.ReportOrderStoreBehavior(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, nil)
}

func (o *OrderHandler) GetOrderBehaviorEvents(c *fiber.Ctx) error {
	orderIDStr := c.Params("order_id")
	orderID, err := strconv.ParseInt(orderIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}
	events, err := o.orderUsecase.ListOrderBehaviorEvents(c.Context(), orderID)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, events)
}

func (o *OrderHandler) GetOrderCancelBehaviorOptions(c *fiber.Ctx) error {
	orderIDStr := c.Params("order_id")
	orderID, err := strconv.ParseInt(orderIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}
	participantType := c.Query("type")
	opts, err := o.orderUsecase.ListCancelBehaviorOptions(c.Context(), orderID, participantType)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, opts)
}

func (o *OrderHandler) GetOrderReportBehaviorOptions(c *fiber.Ctx) error {
	orderIDStr := c.Params("order_id")
	orderID, err := strconv.ParseInt(orderIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}
	participantType := c.Query("type")
	opts, err := o.orderUsecase.ListReportBehaviorOptions(c.Context(), orderID, participantType)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, opts)
}

func (o *OrderHandler) UpdateRiderLocation(c *fiber.Ctx) error {
	orderIDStr := c.Params("order_id")
	orderID, err := strconv.ParseInt(orderIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}
	req := &model.RiderLocationUpdateRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}
	if err := o.orderUsecase.UpdateRiderLocation(c.Context(), orderID, req.Latitude, req.Longitude); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, nil)
}

func (o *OrderHandler) GetOrderHistory(c *fiber.Ctx) error {
	req := &model.FindOrderHistoryPaginationRequest{}
	utils.InitUniversalOffsetPaginationFromQuery(c, &req.UniversalPaginationRequest)

	// include_detail: when true, response includes StoreInfo, CustomerInfo, RiderInfo (default false)
	req.IncludeDetail = c.Query("include_detail") == "true"
	req.HistoryViewType = c.Query("type")

	// Call usecase
	paginationResponse, err := o.orderUsecase.FindOrderHistoryPagination(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}

	// Return response with header, data, pagination structure
	return response.SuccessWithPagination(c, fiber.StatusOK, constants.OperationSuccess, paginationResponse.OrderHistories, paginationResponse.Pagination)
}

func (o *OrderHandler) GetOrderDetail(c *fiber.Ctx) error {
	orderIDStr := c.Params("order_id")
	orderID, err := strconv.ParseInt(orderIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	// type query is used for detail view context, e.g. type=admin.
	detailType := c.Query("type")
	orderDetail, err := o.orderUsecase.FindOrderDetail(c.Context(), orderID, detailType)
	if err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, orderDetail)
}
