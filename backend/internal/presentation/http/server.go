package http

import (
	"log"
	"log/slog"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/config"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

type HTTPServer struct {
	app    *fiber.App
	router *Router
	config *config.Config
	port   string
}

func NewHTTPServer(
	authUsecase usecase.AuthUsecase,
	profileUsecase usecase.ProfileUsecase,
	sessionMiddleware *middleware.SessionMiddleware,
	authMiddleware *middleware.AuthMiddleware,
	permissionMiddleware *middleware.PermissionMiddleware,
	storeUsecase usecase.StoreUsecase,
	menuUsecase usecase.MenuUsecase,
	favouriteStoreUsecase usecase.FavouriteStoreUsecase,
	cartUsecase usecase.CartUsecase,
	addressUsecase usecase.AddressUsecase,
	orderUsecase usecase.OrderUsecase,
	reviewUsecase usecase.ReviewUsecase,
	notificationUsecase usecase.NotificationUsecase,
	recommendationUsecase usecase.RecommendationUsecase,
	riderUsecase usecase.RiderUsecase,
	adminDirectoryUsecase usecase.AdminDirectoryUsecase,
	storeCategoryUsecase usecase.StoreCategoryUsecase,
	behaviorScoreUsecase usecase.BehaviorScoreUsecase,
	minioClient service.MinIOClientService,
	jwtService service.JWTService,
	cfg *config.Config,
) *HTTPServer {
	router := NewRouter(authUsecase, profileUsecase, storeUsecase, menuUsecase, favouriteStoreUsecase, cartUsecase, addressUsecase, orderUsecase, reviewUsecase, notificationUsecase, recommendationUsecase, riderUsecase, adminDirectoryUsecase, storeCategoryUsecase, behaviorScoreUsecase, minioClient, jwtService)

	// Determine port
	port := cfg.Server.Port
	if port == "" {
		port = "8080"
	}

	app := fiber.New(fiber.Config{
		AppName:      "KU Food Delivery Service",
		ServerHeader: "KU Food Delivery Service v1.0.0",
		ErrorHandler: func(c *fiber.Ctx, err error) error {
			// Map Fiber errors to our standardized i18n response
			if e, ok := err.(*fiber.Error); ok {
				switch e.Code {
				case fiber.StatusNotFound:
					return response.Error(c, fiber.StatusNotFound, constants.MsgNotFound)
				case fiber.StatusBadRequest:
					return response.Error(c, fiber.StatusBadRequest, constants.MsgBadRequest)
				case fiber.StatusUnauthorized:
					return response.Error(c, fiber.StatusUnauthorized, constants.MsgUnauthorized)
				case fiber.StatusForbidden:
					return response.Error(c, fiber.StatusForbidden, constants.MsgForbidden)
				case fiber.StatusConflict:
					return response.Error(c, fiber.StatusConflict, constants.MsgConflict)
				case fiber.StatusMethodNotAllowed:
					return response.Error(c, fiber.StatusNotFound, constants.MsgNotFound)
				case fiber.StatusTooManyRequests:
					return response.Error(c, fiber.StatusTooManyRequests, constants.MsgTooManyRequests)
				case fiber.StatusServiceUnavailable:
					return response.Error(c, fiber.StatusServiceUnavailable, constants.MsgServiceUnavailable)
				default:
					slog.Error(err.Error())
					return response.Error(c, fiber.StatusInternalServerError, constants.MsgInternalError)
				}
			}

			// Handle our domain-specific errors (AppError) and fallback to 500
			return response.HandleError(c, err)
		},
	})

	// // Use encrypted cookies middleware for security
	// app.Use(encryptcookie.New(encryptcookie.Config{
	// 	Key:    cfg.Cookie.Secret,
	// 	Except: []string{"csrf_"}, // exclude these cookies from encryption
	// }))

	// // Swagger documentation route
	// app.Get("/swagger/*", swagger.New())

	// Setup routes with middleware
	router.SetupRoutes(app, sessionMiddleware, authMiddleware, permissionMiddleware)

	return &HTTPServer{
		app:    app,
		router: router,
		config: cfg,
		port:   port,
	}
}

// Start starts the HTTP server
func (s *HTTPServer) Start() error {
	log.Printf("🚀 HTTP server starting on port %s", s.port)
	log.Printf("📊 Health check: http://localhost:%s/api/v1/health", s.port)
	log.Printf("📖 API Documentation: http://localhost:%s/swagger/index.html", s.port)

	return s.app.Listen(":" + s.port)
}

// Stop stops the HTTP server gracefully
func (s *HTTPServer) Stop() error {
	return s.app.ShutdownWithTimeout(30 * time.Second)
}

// GetName returns the server name
func (s *HTTPServer) GetName() string {
	return "HTTP Server"
}

// GetPort returns the server port
func (s *HTTPServer) GetPort() string {
	return s.port
}

// GetApp returns the fiber app instance (for testing purposes)
func (s *HTTPServer) GetApp() *fiber.App {
	return s.app
}
