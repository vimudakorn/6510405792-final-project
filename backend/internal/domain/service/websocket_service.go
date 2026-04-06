package service

import (
	"time"

	"github.com/google/uuid"
)

// ReadyRiderInfo holds profile and optional location for a rider who is "ready to accept work".
type ReadyRiderInfo struct {
	ProfileID  uuid.UUID
	Latitude   float64
	Longitude  float64
	UpdatedAt  time.Time
}

// WebSocketService defines the interface for WebSocket operations
type WebSocketService interface {
	// 1. Broadcast to all connected clients
	BroadcastToAll(event string, data interface{}) error

	// 2. Send to specific profile ID
	SendToProfile(profileID uuid.UUID, event string, data interface{}) error

	// 3. Send to specific role and profile ID (for superapp layout switching)
	SendToRoleAndProfile(role string, profileID uuid.UUID, event string, data interface{}) error

	// 4. Send to order room (all participants: customer, store, rider, admin)
	SendToOrderRoom(orderID int64, event string, data interface{}) error

	// Room management
	JoinOrderRoom(socketID string, orderID int64, profileID uuid.UUID, roles []string) error
	LeaveOrderRoom(socketID string, orderID int64) error
	JoinRoleRoom(socketID string, role string, profileID uuid.UUID) error
	LeaveRoleRoom(socketID string, role string) error

	// Subscription management (for superapp)
	SubscribeToRole(socketID string, role string, profileID uuid.UUID) error
	UnsubscribeFromRole(socketID string, role string) error

	// Socket management
	// jwtRoles: all roles from access token (e.g. other capability checks); rider_ready is validated against the riders table in the usecase layer.
	RegisterSocket(socketID string, profileID uuid.UUID, roles []string, jwtRoles []string) error
	UnregisterSocket(socketID string) error
	GetSocketProfileID(socketID string) (uuid.UUID, bool)
	GetSocketRoles(socketID string) ([]string, bool)
	GetSocketJWTRoles(socketID string) ([]string, bool)
	
	// Internal methods for socket instance management (used by handlers)
	RegisterSocketInstance(socketID string, socket interface{}) // socket is *socketio.Socket
	UnregisterSocketInstance(socketID string)

	// Rider location in-memory (per order); cleared on order complete/cancel
	SetRiderLocation(orderID int64, latitude, longitude float64)
	GetRiderLocation(orderID int64) (latitude, longitude float64, ok bool)
	ClearRiderLocation(orderID int64)

	// Rider ready to accept work (in-memory; cleared on disconnect)
	SetRiderReady(profileID uuid.UUID, latitude, longitude float64)
	SetRiderNotReady(profileID uuid.UUID)
	GetReadyRiders() []ReadyRiderInfo
}

