package handler

import (
	"context"
	"encoding/json"
	"log/slog"
	"strconv"

	"github.com/doquangtan/socketio/v4"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
)

// OrderHandler handles order room join/leave operations for order domain
type OrderHandler struct {
	orderUsecase      usecase.OrderUsecase
	connectionHandler *ConnectionHandler
}

// NewOrderHandler creates a new order handler
func NewOrderHandler(orderUsecase usecase.OrderUsecase, connectionHandler *ConnectionHandler) *OrderHandler {
	return &OrderHandler{
		orderUsecase:      orderUsecase,
		connectionHandler: connectionHandler,
	}
}

// JoinOrderRoomRequest represents the request to join an order room
type JoinOrderRoomRequest struct {
	OrderID int64 `json:"order_id"`
}

// HandleJoinOrderRoom handles joining an order room
func (h *OrderHandler) HandleJoinOrderRoom(socket *socketio.Socket, event *socketio.EventPayload) {
	socketID := socket.Id

	// Get profile ID
	profileIDStr, ok := h.connectionHandler.GetProfileID(socketID)
	if !ok {
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Not authenticated",
		})
		return
	}

	// Parse orderID from event data
	var req JoinOrderRoomRequest
	if len(event.Data) > 0 {
		if dataBytes, err := json.Marshal(event.Data[0]); err == nil {
			if err := json.Unmarshal(dataBytes, &req); err != nil {
				slog.Warn("Failed to parse join order room request", "error", err)
				socket.Emit(constants.EventError, map[string]interface{}{
					"message": "Invalid request format. Expected: {\"order_id\": 123}",
				})
				return
			}
		} else {
			// Try to parse as number directly
			if numStr, ok := event.Data[0].(string); ok {
				if orderID, err := strconv.ParseInt(numStr, 10, 64); err == nil {
					req.OrderID = orderID
				}
			} else if orderID, ok := event.Data[0].(float64); ok {
				req.OrderID = int64(orderID)
			}
		}
	}

	if req.OrderID == 0 {
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Order ID is required",
		})
		return
	}

	// Create context with profile ID
	ctx := context.WithValue(context.Background(), constants.ProfileIDLocalKey, profileIDStr)

	// Call usecase to handle business logic
	err := h.orderUsecase.JoinOrderRoom(ctx, socketID, req.OrderID)
	if err != nil {
		slog.Warn("Failed to join order room", "error", err)

		// Map exceptions to user-friendly messages
		var errorMessage string
		if appErr, ok := err.(*exceptions.AppError); ok {
			errorMessage = appErr.Message
		} else {
			errorMessage = "Failed to join order room"
		}

		socket.Emit(constants.EventError, map[string]interface{}{
			"message": errorMessage,
		})
		return
	}

	// Send joined room confirmation
	socket.Emit(constants.EventJoinedRoom, map[string]interface{}{
		"order_id": req.OrderID,
		"message":  "Successfully joined order room",
	})

	// Send order tracking information after joining
	orderDetail, err := h.orderUsecase.FindOrderDetail(ctx, req.OrderID, "")
	if err != nil {
		slog.Warn("Failed to get order detail for tracking", "error", err)
		// Continue without sending tracking - user already joined the room
	} else {
		// Send order tracking event to the socket that just joined
		socket.Emit(constants.EventOrderTracking, orderDetail)
	}
}

// HandleLeaveOrderRoom handles leaving an order room
func (h *OrderHandler) HandleLeaveOrderRoom(socket *socketio.Socket, event *socketio.EventPayload) {
	socketID := socket.Id

	// Get profile ID
	profileIDStr, ok := h.connectionHandler.GetProfileID(socketID)
	if !ok {
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Not authenticated",
		})
		return
	}

	// Parse orderID from event data
	var req JoinOrderRoomRequest
	if len(event.Data) > 0 {
		if dataBytes, err := json.Marshal(event.Data[0]); err == nil {
			if err := json.Unmarshal(dataBytes, &req); err != nil {
				slog.Warn("Failed to parse leave order room request", "error", err)
				socket.Emit(constants.EventError, map[string]interface{}{
					"message": "Invalid request format. Expected: {\"order_id\": 123}",
				})
				return
			}
		} else {
			// Try to parse as number directly
			if numStr, ok := event.Data[0].(string); ok {
				if orderID, err := strconv.ParseInt(numStr, 10, 64); err == nil {
					req.OrderID = orderID
				}
			} else if orderID, ok := event.Data[0].(float64); ok {
				req.OrderID = int64(orderID)
			}
		}
	}

	if req.OrderID == 0 {
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Order ID is required",
		})
		return
	}

	// Create context with profile ID
	ctx := context.WithValue(context.Background(), constants.ProfileIDLocalKey, profileIDStr)

	// Call usecase to handle business logic
	err := h.orderUsecase.LeaveOrderRoom(ctx, socketID, req.OrderID)
	if err != nil {
		slog.Warn("Failed to leave order room", "error", err)

		// Map exceptions to user-friendly messages
		var errorMessage string
		if appErr, ok := err.(*exceptions.AppError); ok {
			errorMessage = appErr.Message
		} else {
			errorMessage = "Failed to leave order room"
		}

		socket.Emit(constants.EventError, map[string]interface{}{
			"message": errorMessage,
		})
		return
	}

	socket.Emit(constants.EventLeftRoom, map[string]interface{}{
		"order_id": req.OrderID,
		"message":  "Successfully left order room",
	})
}

// UpdateRiderLocationRequest is the payload for update_rider_location event
type UpdateRiderLocationRequest struct {
	OrderID   int64   `json:"order_id"`
	Latitude  float64 `json:"latitude"`
	Longitude float64 `json:"longitude"`
}

// HandleUpdateRiderLocation handles rider sending their lat/long for an order (realtime tracking).
func (h *OrderHandler) HandleUpdateRiderLocation(socket *socketio.Socket, event *socketio.EventPayload) {
	profileIDStr, ok := h.connectionHandler.GetProfileID(socket.Id)
	if !ok {
		socket.Emit(constants.EventError, map[string]interface{}{"message": "Not authenticated"})
		return
	}

	var req UpdateRiderLocationRequest
	if len(event.Data) > 0 {
		if dataBytes, err := json.Marshal(event.Data[0]); err == nil {
			_ = json.Unmarshal(dataBytes, &req)
		}
		// Fallback: order_id may come as float64 or string from client
		if req.OrderID == 0 {
			if m, ok := event.Data[0].(map[string]interface{}); ok {
				if id, ok := m["order_id"]; ok {
					switch v := id.(type) {
					case float64:
						req.OrderID = int64(v)
					case string:
						if parsed, err := strconv.ParseInt(v, 10, 64); err == nil {
							req.OrderID = parsed
						}
					}
				}
				if lat, ok := m["latitude"]; ok {
					if f, ok := lat.(float64); ok {
						req.Latitude = f
					}
				}
				if lng, ok := m["longitude"]; ok {
					if f, ok := lng.(float64); ok {
						req.Longitude = f
					}
				}
			}
		}
	}
	if req.OrderID == 0 {
		socket.Emit(constants.EventError, map[string]interface{}{"message": "order_id is required"})
		return
	}

	ctx := context.WithValue(context.Background(), constants.ProfileIDLocalKey, profileIDStr)
	err := h.orderUsecase.UpdateRiderLocation(ctx, req.OrderID, req.Latitude, req.Longitude)
	if err != nil {
		slog.Warn("Failed to update rider location", "order_id", req.OrderID, "error", err)
		var errorMessage string
		if appErr, ok := err.(*exceptions.AppError); ok {
			errorMessage = appErr.Message
		} else {
			errorMessage = "Failed to update rider location"
		}
		socket.Emit(constants.EventError, map[string]interface{}{"message": errorMessage})
	}
}
