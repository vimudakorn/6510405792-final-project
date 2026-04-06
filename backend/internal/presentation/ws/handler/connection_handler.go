package handler

import (
	"context"
	"log/slog"
	"sync"

	"github.com/doquangtan/socketio/v4"
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

// ConnectionHandler handles WebSocket connection events
type ConnectionHandler struct {
	profileUsecase usecase.ProfileUsecase
	orderUsecase   usecase.OrderUsecase
	notificationUC usecase.NotificationUsecase
	wsService      service.WebSocketService
	socketProfiles map[string]string
	mu             *sync.RWMutex
}

// NewConnectionHandler creates a new connection handler
func NewConnectionHandler(
	profileUsecase usecase.ProfileUsecase,
	orderUsecase usecase.OrderUsecase,
	notificationUsecase usecase.NotificationUsecase,
	wsService service.WebSocketService,
	socketProfiles map[string]string,
	mu *sync.RWMutex,
) *ConnectionHandler {
	return &ConnectionHandler{
		profileUsecase: profileUsecase,
		orderUsecase:   orderUsecase,
		notificationUC: notificationUsecase,
		wsService:      wsService,
		socketProfiles: socketProfiles,
		mu:             mu,
	}
}

// HandleConnection handles new WebSocket connections.
// jwtRoles are all roles from the access token; selectedRole is the UI/context role for this socket.
func (h *ConnectionHandler) HandleConnection(socket *socketio.Socket, profileIDStr string, selectedRole string, jwtRoles []string) {
	socketID := socket.Id
	slog.Info("WebSocket client connected", "socket_id", socketID, "selected_role", selectedRole)

	// Store profile_id for this socket
	if profileIDStr != "" {
		h.mu.Lock()
		h.socketProfiles[socketID] = profileIDStr
		h.mu.Unlock()

		// Parse profile ID
		profileID, err := uuid.Parse(profileIDStr)
		if err == nil {
			// Use selected role as the primary role for this connection
			roles := []string{selectedRole}

			// Register socket with WebSocket service
			if h.wsService != nil {
				// Register socket instance
				h.wsService.RegisterSocketInstance(socketID, socket)
				// Register socket with profile and selected role
				if err := h.wsService.RegisterSocket(socketID, profileID, roles, jwtRoles); err != nil {
					slog.Warn("Failed to register socket with WebSocket service", "error", err)
				}
			}
		}

		// Create context for usecase
		ctx := context.WithValue(context.Background(), constants.ProfileIDLocalKey, profileIDStr)

		// Get profile info and send welcome message
		profile, err := h.profileUsecase.GetProfileInfo(ctx)
		if err == nil {
			// Send welcome message with user name and selected role
			socket.Emit(constants.EventWelcome, map[string]interface{}{
				"message": "Hello " + profile.FullName + "!",
				"profile": map[string]interface{}{
					"profile_id": profileIDStr,
					"full_name":  profile.FullName,
					"email":      profile.Email,
					"role":       selectedRole,
				},
			})
		} else {
			slog.Warn("Failed to get profile info on connection", "error", err)
		}

		// Send active orders for realtime tracking
		if h.orderUsecase != nil {
			activeOrders, err := h.orderUsecase.GetActiveOrders(ctx)
			if err == nil {
				socket.Emit(constants.EventOrderStatusUpdate, activeOrders)
			} else {
				slog.Warn("Failed to get active orders on connection", "error", err)
			}
		}

		// Send notification unread counts
		if h.notificationUC != nil {
			counts, err := h.notificationUC.GetUnreadCounts(ctx)
			if err == nil {
				socket.Emit(constants.EventNotificationCounts, counts)
			} else {
				slog.Warn("Failed to get notification counts on connection", "error", err)
			}
		}
	}
}

// GetProfileID retrieves profile ID for a socket
func (h *ConnectionHandler) GetProfileID(socketID string) (string, bool) {
	h.mu.RLock()
	defer h.mu.RUnlock()
	profileID, ok := h.socketProfiles[socketID]
	return profileID, ok
}

// RemoveProfileID removes profile ID for a socket
func (h *ConnectionHandler) RemoveProfileID(socketID string) {
	h.mu.Lock()
	defer h.mu.Unlock()
	delete(h.socketProfiles, socketID)

	// Unregister from WebSocket service
	if h.wsService != nil {
		h.wsService.UnregisterSocketInstance(socketID)
		if err := h.wsService.UnregisterSocket(socketID); err != nil {
			slog.Warn("Failed to unregister socket from WebSocket service", "error", err)
		}
	}
}
