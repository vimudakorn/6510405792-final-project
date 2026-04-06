package handler

import (
	"log/slog"

	"github.com/doquangtan/socketio/v4"
)

// DisconnectHandler handles disconnect events
type DisconnectHandler struct {
	connectionHandler *ConnectionHandler
}

// NewDisconnectHandler creates a new disconnect handler
func NewDisconnectHandler(connectionHandler *ConnectionHandler) *DisconnectHandler {
	return &DisconnectHandler{
		connectionHandler: connectionHandler,
	}
}

// HandleDisconnect handles disconnect event from client
func (h *DisconnectHandler) HandleDisconnect(socket *socketio.Socket, event *socketio.EventPayload) {
	socketID := socket.Id
	slog.Info("Client disconnected", "socket_id", socketID)

	// Clean up stored profile ID
	h.connectionHandler.RemoveProfileID(socketID)
}
