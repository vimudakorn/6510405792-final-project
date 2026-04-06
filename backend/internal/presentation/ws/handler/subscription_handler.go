package handler

import (
	"encoding/json"
	"log/slog"

	"github.com/doquangtan/socketio/v4"
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

// SubscriptionHandler handles role subscription/unsubscription for superapp
type SubscriptionHandler struct {
	wsService         service.WebSocketService
	connectionHandler *ConnectionHandler
}

// NewSubscriptionHandler creates a new subscription handler
func NewSubscriptionHandler(wsService service.WebSocketService, connectionHandler *ConnectionHandler) *SubscriptionHandler {
	return &SubscriptionHandler{
		wsService:         wsService,
		connectionHandler: connectionHandler,
	}
}

// SubscribeRoleRequest represents the request to subscribe to a role
type SubscribeRoleRequest struct {
	Role string `json:"role"`
}

// HandleSubscribeRole handles role subscription (for superapp layout switching)
func (h *SubscriptionHandler) HandleSubscribeRole(socket *socketio.Socket, event *socketio.EventPayload) {
	socketID := socket.Id

	// Get profile ID
	profileIDStr, ok := h.connectionHandler.GetProfileID(socketID)
	if !ok {
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Not authenticated",
		})
		return
	}

	// Parse role from event data
	var req SubscribeRoleRequest
	if len(event.Data) > 0 {
		// Try to unmarshal the first element
		if dataBytes, err := json.Marshal(event.Data[0]); err == nil {
			if err := json.Unmarshal(dataBytes, &req); err != nil {
				slog.Warn("Failed to parse subscribe role request", "error", err)
				socket.Emit(constants.EventError, map[string]interface{}{
					"message": "Invalid request format",
				})
				return
			}
		}
	}

	if req.Role == "" {
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Role is required",
		})
		return
	}

	// Get profile ID as UUID
	profileID, err := uuid.Parse(profileIDStr)
	if err != nil {
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Invalid profile ID",
		})
		return
	}

	// Subscribe to role room
	err = h.wsService.SubscribeToRole(socketID, req.Role, profileID)
	if err != nil {
		slog.Warn("Failed to subscribe to role", "error", err)
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Failed to subscribe to role",
		})
		return
	}

	socket.Emit(constants.EventSubscribed, map[string]interface{}{
		"role":    req.Role,
		"message": "Successfully subscribed to " + req.Role + " room",
	})
}

// HandleUnsubscribeRole handles role unsubscription
func (h *SubscriptionHandler) HandleUnsubscribeRole(socket *socketio.Socket, event *socketio.EventPayload) {
	socketID := socket.Id

	// Get profile ID
	_, ok := h.connectionHandler.GetProfileID(socketID)
	if !ok {
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Not authenticated",
		})
		return
	}

	// Parse role from event data
	var req SubscribeRoleRequest
	if len(event.Data) > 0 {
		if dataBytes, err := json.Marshal(event.Data[0]); err == nil {
			if err := json.Unmarshal(dataBytes, &req); err != nil {
				slog.Warn("Failed to parse unsubscribe role request", "error", err)
				socket.Emit(constants.EventError, map[string]interface{}{
					"message": "Invalid request format",
				})
				return
			}
		}
	}

	if req.Role == "" {
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Role is required",
		})
		return
	}

	// Unsubscribe from role room
	err := h.wsService.UnsubscribeFromRole(socketID, req.Role)
	if err != nil {
		slog.Warn("Failed to unsubscribe from role", "error", err)
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Failed to unsubscribe from role",
		})
		return
	}

	socket.Emit(constants.EventUnsubscribed, map[string]interface{}{
		"role":    req.Role,
		"message": "Successfully unsubscribed from " + req.Role + " room",
	})
}
