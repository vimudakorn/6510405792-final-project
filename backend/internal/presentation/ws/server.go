package ws

import (
	"context"
	"log"
	"net/http"
	"sync"
	"time"

	"github.com/doquangtan/socketio/v4"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/config"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/ws/handler"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/ws/middleware"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

type WebSocketServer struct {
	server         *socketio.Io
	jwtService     service.JWTService
	profileUsecase usecase.ProfileUsecase
	orderUsecase   usecase.OrderUsecase
	notificationUC usecase.NotificationUsecase
	wsService      service.WebSocketService
	// Store profile IDs by socket ID
	socketProfiles map[string]string
	mu             sync.RWMutex
	port           string
	httpServer     *http.Server
	// Handlers and middleware
	authMiddleware      *middleware.AuthMiddleware
	connectionHandler   *handler.ConnectionHandler
	helloHandler        *handler.HelloHandler
	disconnectHandler   *handler.DisconnectHandler
	subscriptionHandler *handler.SubscriptionHandler
	orderHandler        *handler.OrderHandler
	riderReadyHandler   *handler.RiderReadyHandler
}

func NewWebSocketServer(
	sioServer *socketio.Io,
	jwtService service.JWTService,
	authUsecase usecase.AuthUsecase,
	profileUsecase usecase.ProfileUsecase,
	orderUsecase usecase.OrderUsecase,
	notificationUsecase usecase.NotificationUsecase,
	riderUsecase usecase.RiderUsecase,
	wsService service.WebSocketService,
	cfg *config.Config,
) *WebSocketServer {
	// Determine WebSocket server port (use different port from HTTP server)
	wsPort := cfg.Server.Port
	if wsPort == "" {
		wsPort = "8080"
	}
	// Use port + 1 for WebSocket server, or use environment variable if set
	wsPort = "8081" // Default to 8081 for WebSocket

	wsServer := &WebSocketServer{
		server:         sioServer,
		jwtService:     jwtService,
		profileUsecase: profileUsecase,
		orderUsecase:   orderUsecase,
		notificationUC: notificationUsecase,
		wsService:      wsService,
		socketProfiles: make(map[string]string),
		port:           wsPort,
	}

	// Initialize handlers and middleware
	wsServer.authMiddleware = middleware.NewAuthMiddleware(jwtService, authUsecase)
	wsServer.connectionHandler = handler.NewConnectionHandler(profileUsecase, orderUsecase, notificationUsecase, wsService, wsServer.socketProfiles, &wsServer.mu)
	wsServer.helloHandler = handler.NewHelloHandler(profileUsecase, wsServer.connectionHandler)
	wsServer.disconnectHandler = handler.NewDisconnectHandler(wsServer.connectionHandler)

	// Initialize subscription handler (if wsService is available)
	if wsService != nil {
		wsServer.subscriptionHandler = handler.NewSubscriptionHandler(wsService, wsServer.connectionHandler)
	}

	// Initialize order handler (if orderUsecase is available)
	if orderUsecase != nil {
		wsServer.orderHandler = handler.NewOrderHandler(orderUsecase, wsServer.connectionHandler)
	}

	// Initialize rider ready handler (if wsService is available)
	if wsService != nil {
		wsServer.riderReadyHandler = handler.NewRiderReadyHandler(wsService, wsServer.connectionHandler, orderUsecase, riderUsecase)
	}

	// Setup handlers
	wsServer.SetupHandlers()

	// Setup HTTP server for Socket.IO
	wsServer.setupHTTPServer()

	return wsServer
}

// GetServer returns the socket.io server instance
func (s *WebSocketServer) GetServer() *socketio.Io {
	return s.server
}

// setupHTTPServer sets up the HTTP server for Socket.IO
func (s *WebSocketServer) setupHTTPServer() {
	mux := http.NewServeMux()
	mux.Handle("/socket.io/", s.server)

	s.httpServer = &http.Server{
		Addr:         ":" + s.port,
		Handler:      mux,
		ReadTimeout:  15 * time.Second,
		WriteTimeout: 15 * time.Second,
		IdleTimeout:  60 * time.Second,
	}
}

// Start starts the WebSocket server on a separate HTTP server
func (s *WebSocketServer) Start() error {
	log.Printf("🚀 WebSocket server starting on port %s", s.port)
	log.Printf("📡 Socket.IO endpoint: http://localhost:%s/socket.io/", s.port)

	if err := s.httpServer.ListenAndServe(); err != nil && err != http.ErrServerClosed {
		return err
	}
	return nil
}

// Stop stops the WebSocket server gracefully
func (s *WebSocketServer) Stop() error {
	if s.httpServer != nil {
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		if err := s.httpServer.Shutdown(ctx); err != nil {
			return err
		}
	}
	s.server.Close()
	return nil
}

// GetPort returns the WebSocket server port
func (s *WebSocketServer) GetPort() string {
	return s.port
}

// SetupHandlers sets up all WebSocket handlers
func (s *WebSocketServer) SetupHandlers() {
	// Setup authentication using OnAuthentication hook
	s.server.OnAuthentication(func(socketID string, namespace string, params map[string]string) bool {
		return s.authMiddleware.Authenticate(socketID, namespace, params)
	})

	// Handle connection after successful authentication
	s.server.OnConnection(func(socket *socketio.Socket) {
		profileIDStr, selectedRole, jwtRoles := s.authMiddleware.GetAndRemoveAuth(socket.Id, socket.Nps)

		s.connectionHandler.HandleConnection(socket, profileIDStr, selectedRole, jwtRoles)

		// Register event handlers
		socket.On(constants.EventHello, func(event *socketio.EventPayload) {
			s.helloHandler.HandleHello(socket, event)
		})

		socket.On(constants.EventDisconnect, func(event *socketio.EventPayload) {
			s.disconnectHandler.HandleDisconnect(socket, event)
		})

		// Subscription handlers (for superapp)
		if s.subscriptionHandler != nil {
			socket.On(constants.EventSubscribeRole, func(event *socketio.EventPayload) {
				s.subscriptionHandler.HandleSubscribeRole(socket, event)
			})

			socket.On(constants.EventUnsubscribeRole, func(event *socketio.EventPayload) {
				s.subscriptionHandler.HandleUnsubscribeRole(socket, event)
			})
		}

		// Order handlers (for order chat/updates)
		if s.orderHandler != nil {
			socket.On(constants.EventJoinOrderRoom, func(event *socketio.EventPayload) {
				s.orderHandler.HandleJoinOrderRoom(socket, event)
			})

			socket.On(constants.EventLeaveOrderRoom, func(event *socketio.EventPayload) {
				s.orderHandler.HandleLeaveOrderRoom(socket, event)
			})

			socket.On(constants.EventUpdateRiderLocation, func(event *socketio.EventPayload) {
				s.orderHandler.HandleUpdateRiderLocation(socket, event)
			})
		}

		// Rider ready handlers
		if s.riderReadyHandler != nil {
			socket.On(constants.EventRiderReady, func(event *socketio.EventPayload) {
				s.riderReadyHandler.HandleRiderReady(socket, event)
			})
			socket.On(constants.EventRiderNotReady, func(event *socketio.EventPayload) {
				s.riderReadyHandler.HandleRiderNotReady(socket, event)
			})
		}
	})
}
