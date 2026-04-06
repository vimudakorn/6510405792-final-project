package handler

import (
	"context"
	"log/slog"

	"github.com/doquangtan/socketio/v4"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

// HelloHandler handles hello events
type HelloHandler struct {
	profileUsecase    usecase.ProfileUsecase
	connectionHandler *ConnectionHandler
}

// NewHelloHandler creates a new hello handler
func NewHelloHandler(profileUsecase usecase.ProfileUsecase, connectionHandler *ConnectionHandler) *HelloHandler {
	return &HelloHandler{
		profileUsecase:    profileUsecase,
		connectionHandler: connectionHandler,
	}
}

// HandleHello handles hello event from client
func (h *HelloHandler) HandleHello(socket *socketio.Socket, event *socketio.EventPayload) {
	socketID := socket.Id

	// Get profile ID from stored map
	profileIDStr, ok := h.connectionHandler.GetProfileID(socketID)
	if !ok || profileIDStr == "" {
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Not authenticated. Please reconnect with auth token.",
		})
		return
	}

	// Create context for usecase
	ctx := context.WithValue(context.Background(), constants.ProfileIDLocalKey, profileIDStr)
	profile, err := h.profileUsecase.GetProfileInfo(ctx)
	if err != nil {
		slog.Warn("Failed to get profile info in hello handler", "error", err)
		socket.Emit(constants.EventError, map[string]interface{}{
			"message": "Failed to get profile info",
		})
		return
	}

	// Send hello message with user name
	socket.Emit(constants.EventHelloResponse, map[string]interface{}{
		"message": "Hello " + profile.FullName + "!",
		"profile": map[string]interface{}{
			"profile_id": profileIDStr,
			"full_name":  profile.FullName,
			"email":      profile.Email,
		},
	})
}
