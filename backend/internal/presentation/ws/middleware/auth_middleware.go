package middleware

import (
	"context"
	"log/slog"
	"sync"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
)

// pendingWSAuth holds handshake data for one Socket.IO connection (keyed by socketId|namespace).
type pendingWSAuth struct {
	ProfileID    string
	SelectedRole string
	// EffectiveRoles: roles resolved from DB at handshake (same semantics as former JWTRoles for the socket).
	EffectiveRoles []string
}

// AuthMiddleware handles WebSocket authentication
type AuthMiddleware struct {
	jwtService   service.JWTService
	authUsecase  usecase.AuthUsecase
	pending      map[string]*pendingWSAuth
	mu           sync.RWMutex
	pendingKeyFn func(socketID, namespace string) string
}

func pendingAuthKey(socketID, namespace string) string {
	return socketID + "|" + namespace
}

// NewAuthMiddleware creates a new authentication middleware
func NewAuthMiddleware(jwtService service.JWTService, authUsecase usecase.AuthUsecase) *AuthMiddleware {
	return &AuthMiddleware{
		jwtService:   jwtService,
		authUsecase:  authUsecase,
		pending:      make(map[string]*pendingWSAuth),
		pendingKeyFn: pendingAuthKey,
	}
}

// Authenticate validates the access token, resolves roles from DB, and stores handshake data for this socket+namespace.
func (m *AuthMiddleware) Authenticate(socketID, namespace string, params map[string]string) bool {
	token, ok := params["token"]
	if !ok || token == "" {
		slog.Warn("WebSocket authentication failed: missing token")
		return false
	}

	selectedRole, ok := params["role"]
	if !ok || selectedRole == "" {
		slog.Warn("WebSocket authentication failed: missing role")
		return false
	}

	claims, err := m.jwtService.ValidateAccessToken(token)
	if err != nil {
		slog.Warn("WebSocket authentication failed", "error", err)
		return false
	}

	if m.authUsecase == nil {
		slog.Warn("WebSocket authentication failed: auth usecase not configured")
		return false
	}

	ctx := context.Background()
	dbRoles, err := m.authUsecase.GetProfileRoles(ctx, claims.ProfileID)
	if err != nil {
		slog.Warn("WebSocket authentication failed: could not load roles from DB", "error", err)
		return false
	}

	hasRole := false
	for _, role := range dbRoles {
		if role == selectedRole {
			hasRole = true
			break
		}
	}
	if !hasRole {
		slog.Warn("WebSocket authentication failed: selected role not in DB roles for profile",
			"selected_role", selectedRole,
			"db_roles", dbRoles,
		)
		return false
	}

	profileIDStr := claims.ProfileID.String()
	params["profile_id"] = profileIDStr
	params["user_id"] = claims.UserID.String()
	params["selected_role"] = selectedRole

	allRolesStr := ""
	for i, role := range dbRoles {
		if i > 0 {
			allRolesStr += ","
		}
		allRolesStr += role
	}
	params["roles"] = allRolesStr

	rolesCopy := append([]string(nil), dbRoles...)

	key := m.pendingKeyFn(socketID, namespace)
	m.mu.Lock()
	m.pending[key] = &pendingWSAuth{
		ProfileID:      profileIDStr,
		SelectedRole:   selectedRole,
		EffectiveRoles: rolesCopy,
	}
	m.mu.Unlock()

	slog.Info("WebSocket client authenticated",
		"profile_id", profileIDStr,
		"user_id", claims.UserID.String(),
		"selected_role", selectedRole,
		"db_roles", dbRoles,
		"socket_id", socketID,
		"namespace", namespace,
	)

	return true
}

// GetAndRemoveAuth returns and removes the pending handshake for this socket and namespace.
func (m *AuthMiddleware) GetAndRemoveAuth(socketID, namespace string) (profileID, selectedRole string, jwtRoles []string) {
	key := m.pendingKeyFn(socketID, namespace)
	m.mu.Lock()
	defer m.mu.Unlock()
	p, ok := m.pending[key]
	delete(m.pending, key)
	if !ok || p == nil {
		slog.Warn("WebSocket GetAndRemoveAuth: no pending handshake",
			"socket_id", socketID,
			"namespace", namespace,
			"key", key,
		)
		return "", "", nil
	}
	return p.ProfileID, p.SelectedRole, append([]string(nil), p.EffectiveRoles...)
}
