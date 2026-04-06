package service

import (
	"fmt"
	"log/slog"
	"strings"
	"sync"
	"time"

	"github.com/doquangtan/socketio/v4"
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
)

type websocketServiceImpl struct {
	server *socketio.Io

	// Socket management - store socket references for emitting
	socketToProfile   map[string]uuid.UUID        // socketID -> profileID
	socketToRoles     map[string][]string         // socketID -> connection roles (selected UI role)
	socketToJWTRoles  map[string][]string         // socketID -> all roles from JWT at handshake
	socketToInstance  map[string]*socketio.Socket // socketID -> socket instance
	profileToSockets map[uuid.UUID][]string            // profileID -> []socketID

	// Room management
	orderRooms       map[int64]map[string]bool         // orderID -> map[socketID]bool
	roleRooms        map[string]map[string]bool       // role -> map[socketID]bool
	roleProfileRooms map[string]map[string]bool       // "role:profileID" -> map[socketID]bool

	// Repositories for order data
	orderRepo repository.OrderRepository

	// Rider location in-memory per order (cleared on complete/cancel)
	riderLocationByOrderID map[int64]riderLocationEntry

	// Rider ready to accept work (profileID -> location); cleared on disconnect
	readyRiders map[uuid.UUID]readyRiderEntry

	mu sync.RWMutex
}

type readyRiderEntry struct {
	Latitude  float64
	Longitude float64
	UpdatedAt time.Time
}

type riderLocationEntry struct {
	Latitude  float64
	Longitude float64
	UpdatedAt time.Time
}

// NewWebSocketServiceImpl creates a new WebSocket service instance
func NewWebSocketServiceImpl(
	server *socketio.Io,
	orderRepo repository.OrderRepository,
) service.WebSocketService {
	return &websocketServiceImpl{
		server:                 server,
		socketToProfile:        make(map[string]uuid.UUID),
		socketToRoles:          make(map[string][]string),
		socketToJWTRoles:       make(map[string][]string),
		socketToInstance:       make(map[string]*socketio.Socket),
		profileToSockets:       make(map[uuid.UUID][]string),
		orderRooms:             make(map[int64]map[string]bool),
		roleRooms:              make(map[string]map[string]bool),
		roleProfileRooms:      make(map[string]map[string]bool),
		orderRepo:              orderRepo,
		riderLocationByOrderID: make(map[int64]riderLocationEntry),
		readyRiders:            make(map[uuid.UUID]readyRiderEntry),
	}
}

// BroadcastToAll sends message to all connected clients
func (s *websocketServiceImpl) BroadcastToAll(event string, data interface{}) error {
	s.mu.RLock()
	defer s.mu.RUnlock()

	// Broadcast to all sockets using socketio server
	// Note: socketio library may need to iterate through all sockets
	slog.Info("Broadcasting to all clients", "event", event)
	
	// Get all sockets and emit
	// Since socketio library doesn't have direct Broadcast method,
	// we need to iterate through all sockets
	for socketID := range s.socketToProfile {
		if err := s.emitToSocket(socketID, event, data); err != nil {
			slog.Warn("Failed to emit to socket", "socket_id", socketID, "error", err)
		}
	}

	return nil
}

// SendToProfile sends message to specific profile
func (s *websocketServiceImpl) SendToProfile(profileID uuid.UUID, event string, data interface{}) error {
	s.mu.RLock()
	defer s.mu.RUnlock()

	socketIDs, ok := s.profileToSockets[profileID]
	if !ok {
		slog.Debug("No sockets found for profile", "profile_id", profileID)
		return nil // No sockets for this profile
	}

	slog.Info("Sending to profile", "profile_id", profileID, "event", event, "socket_count", len(socketIDs))

	for _, socketID := range socketIDs {
		if err := s.emitToSocket(socketID, event, data); err != nil {
			slog.Warn("Failed to emit to socket", "socket_id", socketID, "error", err)
		}
	}

	return nil
}

// SendToRoleAndProfile sends to specific role + profile (for superapp)
func (s *websocketServiceImpl) SendToRoleAndProfile(role string, profileID uuid.UUID, event string, data interface{}) error {
	roomKey := role + ":" + profileID.String()

	s.mu.RLock()
	sockets, ok := s.roleProfileRooms[roomKey]
	s.mu.RUnlock()

	if !ok {
		slog.Debug("No sockets found for role and profile", "role", role, "profile_id", profileID)
		return nil
	}

	slog.Info("Sending to role and profile", "role", role, "profile_id", profileID, "event", event)

	for socketID := range sockets {
		if err := s.emitToSocket(socketID, event, data); err != nil {
			slog.Warn("Failed to emit to socket", "socket_id", socketID, "error", err)
		}
	}

	return nil
}

// SendToOrderRoom sends to all participants in an order
func (s *websocketServiceImpl) SendToOrderRoom(orderID int64, event string, data interface{}) error {
	s.mu.RLock()
	sockets, ok := s.orderRooms[orderID]
	s.mu.RUnlock()

	if !ok {
		slog.Debug("No sockets found for order room", "order_id", orderID)
		return nil
	}

	slog.Info("Sending to order room", "order_id", orderID, "event", event, "socket_count", len(sockets))

	for socketID := range sockets {
		if err := s.emitToSocket(socketID, event, data); err != nil {
			slog.Warn("Failed to emit to socket", "socket_id", socketID, "error", err)
		}
	}

	return nil
}

// JoinOrderRoom adds socket to order room
func (s *websocketServiceImpl) JoinOrderRoom(socketID string, orderID int64, profileID uuid.UUID, roles []string) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	if s.orderRooms[orderID] == nil {
		s.orderRooms[orderID] = make(map[string]bool)
	}
	s.orderRooms[orderID][socketID] = true

	slog.Info("Socket joined order room", "socket_id", socketID, "order_id", orderID, "profile_id", profileID)

	return nil
}

// LeaveOrderRoom removes socket from order room
func (s *websocketServiceImpl) LeaveOrderRoom(socketID string, orderID int64) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	if room, ok := s.orderRooms[orderID]; ok {
		delete(room, socketID)
		if len(room) == 0 {
			delete(s.orderRooms, orderID)
		}
		slog.Info("Socket left order room", "socket_id", socketID, "order_id", orderID)
	}

	return nil
}

// JoinRoleRoom adds socket to role room
func (s *websocketServiceImpl) JoinRoleRoom(socketID string, role string, profileID uuid.UUID) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	if s.roleRooms[role] == nil {
		s.roleRooms[role] = make(map[string]bool)
	}
	s.roleRooms[role][socketID] = true

	slog.Info("Socket joined role room", "socket_id", socketID, "role", role, "profile_id", profileID)

	return nil
}

// LeaveRoleRoom removes socket from role room
func (s *websocketServiceImpl) LeaveRoleRoom(socketID string, role string) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	if room, ok := s.roleRooms[role]; ok {
		delete(room, socketID)
		if len(room) == 0 {
			delete(s.roleRooms, role)
		}
		slog.Info("Socket left role room", "socket_id", socketID, "role", role)
	}

	return nil
}

// SubscribeToRole subscribes socket to role+profile room (for superapp)
func (s *websocketServiceImpl) SubscribeToRole(socketID string, role string, profileID uuid.UUID) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	roomKey := role + ":" + profileID.String()
	if s.roleProfileRooms[roomKey] == nil {
		s.roleProfileRooms[roomKey] = make(map[string]bool)
	}
	s.roleProfileRooms[roomKey][socketID] = true

	slog.Info("Socket subscribed to role", "socket_id", socketID, "role", role, "profile_id", profileID)

	return nil
}

// UnsubscribeFromRole unsubscribes socket from role+profile room
func (s *websocketServiceImpl) UnsubscribeFromRole(socketID string, role string) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	// Find and remove from all roleProfileRooms that match the role
	for roomKey, sockets := range s.roleProfileRooms {
		if strings.HasPrefix(roomKey, role+":") {
			delete(sockets, socketID)
			if len(sockets) == 0 {
				delete(s.roleProfileRooms, roomKey)
			}
		}
	}

	slog.Info("Socket unsubscribed from role", "socket_id", socketID, "role", role)

	return nil
}

// RegisterSocket registers a socket with profile, connection roles, and full JWT role list.
func (s *websocketServiceImpl) RegisterSocket(socketID string, profileID uuid.UUID, roles []string, jwtRoles []string) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	s.socketToProfile[socketID] = profileID
	s.socketToRoles[socketID] = roles
	if len(jwtRoles) > 0 {
		cp := make([]string, len(jwtRoles))
		copy(cp, jwtRoles)
		s.socketToJWTRoles[socketID] = cp
	} else {
		s.socketToJWTRoles[socketID] = nil
	}

	// Add to profile's socket list
	if s.profileToSockets[profileID] == nil {
		s.profileToSockets[profileID] = make([]string, 0)
	}
	s.profileToSockets[profileID] = append(s.profileToSockets[profileID], socketID)

	slog.Info("Socket registered", "socket_id", socketID, "profile_id", profileID, "roles", roles)

	return nil
}

// UnregisterSocket unregisters a socket
func (s *websocketServiceImpl) UnregisterSocket(socketID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	profileID, ok := s.socketToProfile[socketID]
	if !ok {
		return nil // Already unregistered
	}

	// Remove from profile's socket list
	if sockets, ok := s.profileToSockets[profileID]; ok {
		for i, sid := range sockets {
			if sid == socketID {
				s.profileToSockets[profileID] = append(sockets[:i], sockets[i+1:]...)
				break
			}
		}
		if len(s.profileToSockets[profileID]) == 0 {
			delete(s.profileToSockets, profileID)
		}
	}

	// Remove from all rooms
	for orderID, room := range s.orderRooms {
		delete(room, socketID)
		if len(room) == 0 {
			delete(s.orderRooms, orderID)
		}
	}

	for role, room := range s.roleRooms {
		delete(room, socketID)
		if len(room) == 0 {
			delete(s.roleRooms, role)
		}
	}

	for roomKey, room := range s.roleProfileRooms {
		delete(room, socketID)
		if len(room) == 0 {
			delete(s.roleProfileRooms, roomKey)
		}
	}

	// Remove from mappings
	delete(s.socketToProfile, socketID)
	delete(s.socketToRoles, socketID)
	delete(s.socketToJWTRoles, socketID)
	delete(s.socketToInstance, socketID)

	// Clear rider ready state so disconnected rider is not offered jobs
	delete(s.readyRiders, profileID)

	slog.Info("Socket unregistered", "socket_id", socketID, "profile_id", profileID)

	return nil
}

// GetSocketProfileID retrieves profile ID for a socket
func (s *websocketServiceImpl) GetSocketProfileID(socketID string) (uuid.UUID, bool) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	profileID, ok := s.socketToProfile[socketID]
	return profileID, ok
}

// GetSocketRoles retrieves roles for a socket
func (s *websocketServiceImpl) GetSocketRoles(socketID string) ([]string, bool) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	roles, ok := s.socketToRoles[socketID]
	return roles, ok
}

// GetSocketJWTRoles returns a copy of JWT roles stored at handshake (may be empty).
func (s *websocketServiceImpl) GetSocketJWTRoles(socketID string) ([]string, bool) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	roles, ok := s.socketToJWTRoles[socketID]
	if !ok || len(roles) == 0 {
		return nil, ok
	}
	return append([]string(nil), roles...), true
}

// emitToSocket emits event to a specific socket
func (s *websocketServiceImpl) emitToSocket(socketID string, event string, data interface{}) error {
	s.mu.RLock()
	socket, ok := s.socketToInstance[socketID]
	s.mu.RUnlock()

	if !ok || socket == nil {
		return fmt.Errorf("socket not found: %s", socketID)
	}

	// Emit to the socket
	socket.Emit(event, data)
	return nil
}

// RegisterSocketInstance registers a socket instance (called from connection handler)
func (s *websocketServiceImpl) RegisterSocketInstance(socketID string, socket interface{}) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if sock, ok := socket.(*socketio.Socket); ok {
		s.socketToInstance[socketID] = sock
	}
}

// UnregisterSocketInstance removes socket instance
func (s *websocketServiceImpl) UnregisterSocketInstance(socketID string) {
	s.mu.Lock()
	defer s.mu.Unlock()
	delete(s.socketToInstance, socketID)
}

// SetRiderLocation stores the latest rider lat/long for an order in memory.
func (s *websocketServiceImpl) SetRiderLocation(orderID int64, latitude, longitude float64) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.riderLocationByOrderID == nil {
		s.riderLocationByOrderID = make(map[int64]riderLocationEntry)
	}
	s.riderLocationByOrderID[orderID] = riderLocationEntry{
		Latitude:  latitude,
		Longitude: longitude,
		UpdatedAt: time.Now(),
	}
}

// GetRiderLocation returns the latest rider position for an order, if stored.
func (s *websocketServiceImpl) GetRiderLocation(orderID int64) (latitude, longitude float64, ok bool) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	entry, ok := s.riderLocationByOrderID[orderID]
	if !ok {
		return 0, 0, false
	}
	return entry.Latitude, entry.Longitude, true
}

// ClearRiderLocation removes stored rider position for an order (e.g. on complete/cancel).
func (s *websocketServiceImpl) ClearRiderLocation(orderID int64) {
	s.mu.Lock()
	defer s.mu.Unlock()
	delete(s.riderLocationByOrderID, orderID)
}

// SetRiderReady adds or updates a rider in the ready set with optional location.
func (s *websocketServiceImpl) SetRiderReady(profileID uuid.UUID, latitude, longitude float64) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.readyRiders == nil {
		s.readyRiders = make(map[uuid.UUID]readyRiderEntry)
	}
	s.readyRiders[profileID] = readyRiderEntry{
		Latitude:  latitude,
		Longitude: longitude,
		UpdatedAt: time.Now(),
	}
	slog.Debug("Rider set ready", "profile_id", profileID)
}

// SetRiderNotReady removes a rider from the ready set.
func (s *websocketServiceImpl) SetRiderNotReady(profileID uuid.UUID) {
	s.mu.Lock()
	defer s.mu.Unlock()
	delete(s.readyRiders, profileID)
	slog.Debug("Rider set not ready", "profile_id", profileID)
}

// GetReadyRiders returns a copy of all riders currently in the ready set (for ranking without holding lock).
func (s *websocketServiceImpl) GetReadyRiders() []service.ReadyRiderInfo {
	s.mu.RLock()
	defer s.mu.RUnlock()
	if len(s.readyRiders) == 0 {
		return nil
	}
	out := make([]service.ReadyRiderInfo, 0, len(s.readyRiders))
	for pid, e := range s.readyRiders {
		out = append(out, service.ReadyRiderInfo{
			ProfileID: pid,
			Latitude:  e.Latitude,
			Longitude: e.Longitude,
			UpdatedAt: e.UpdatedAt,
		})
	}
	return out
}

