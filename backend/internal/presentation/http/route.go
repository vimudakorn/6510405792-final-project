package http

import (
	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/logger"
	"github.com/gofiber/fiber/v2/middleware/recover"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/handler"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

type Router struct {
	healthHandler             *handler.HealthHandler
	authHandler               *handler.AuthHandler
	profileHandler            *handler.ProfileHandler
	storeHandler              *handler.StoreHandler
	menuHandler               *handler.MenuHandler
	riderHandler              *handler.RiderHandler
	favouriteStoreHandler     *handler.FavouriteStoreHandler
	cartHandler               *handler.CartHandler
	addressHandler            *handler.AddressHandler
	orderHandler              *handler.OrderHandler
	reviewHandler             *handler.ReviewHandler
	notificationHandler       *handler.NotificationHandler
	recommendationHandler     *handler.RecommendationHandler
	mediaHandler              *handler.MediaHandler
	adminDirectoryHandler     *handler.AdminDirectoryHandler
	storeCategoryHandler      *handler.StoreCategoryHandler
	behaviorScoreAdminHandler *handler.BehaviorScoreAdminHandler
}

func NewRouter(authUsecase usecase.AuthUsecase, profileUsecase usecase.ProfileUsecase, storeUsecaes usecase.StoreUsecase, menuUsecase usecase.MenuUsecase, favouriteStoreUsecse usecase.FavouriteStoreUsecase, cartUsecase usecase.CartUsecase, addressUsecase usecase.AddressUsecase, orderUsecase usecase.OrderUsecase, reviewUsecase usecase.ReviewUsecase, notificationUsecase usecase.NotificationUsecase, recommendationUsecase usecase.RecommendationUsecase, riderUsecase usecase.RiderUsecase, adminDirectoryUsecase usecase.AdminDirectoryUsecase, storeCategoryUsecase usecase.StoreCategoryUsecase, behaviorScoreUsecase usecase.BehaviorScoreUsecase, minioClient service.MinIOClientService, jwtService service.JWTService) *Router {
	return &Router{
		healthHandler:             handler.NewHealthHandler(),
		authHandler:               handler.NewAuthHandler(authUsecase),
		profileHandler:            handler.NewProfileHandler(profileUsecase),
		storeHandler:              handler.NewStoreHandler(storeUsecaes),
		menuHandler:               handler.NewMenuHandler(menuUsecase),
		riderHandler:              handler.NewRiderHandler(riderUsecase),
		favouriteStoreHandler:     handler.NewFavouriteStoreHandler(favouriteStoreUsecse),
		cartHandler:               handler.NewCartHandler(cartUsecase),
		addressHandler:            handler.NewAddressHandler(addressUsecase),
		orderHandler:              handler.NewOrderHandler(orderUsecase),
		reviewHandler:             handler.NewReviewHandler(reviewUsecase),
		notificationHandler:       handler.NewNotificationHandler(notificationUsecase),
		recommendationHandler:     handler.NewRecommendationHandler(recommendationUsecase),
		mediaHandler:              handler.NewMediaHandler(minioClient, jwtService),
		adminDirectoryHandler:     handler.NewAdminDirectoryHandler(adminDirectoryUsecase),
		storeCategoryHandler:      handler.NewStoreCategoryHandler(storeCategoryUsecase),
		behaviorScoreAdminHandler: handler.NewBehaviorScoreAdminHandler(behaviorScoreUsecase),
	}
}

func (r *Router) SetupRoutes(app *fiber.App, sessionMiddleware *middleware.SessionMiddleware, authMiddleware *middleware.AuthMiddleware, permissionMiddleware *middleware.PermissionMiddleware) {
	app.Use(recover.New())
	app.Use(logger.New(logger.Config{
		Format: "[${time}] ${status} - ${method} ${path} - ${latency}\n",
	}))

	app.Use(cors.New(cors.Config{
		AllowOrigins: "*",
		AllowMethods: "GET,POST,PUT,PATCH,DELETE,OPTIONS",
		AllowHeaders: "Origin,Content-Type,Accept,Authorization",
	}))

	api := app.Group("/api")
	api.Get("/health", r.healthHandler.HealthCheck)

	v1 := api.Group("/v1")

	v1.Get("/media/*", r.mediaHandler.Serve)

	v1.Get("/me", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{"message": "hello Nut!"})
	})
	auth := v1.Group("/auth")
	auth.Post("/login", r.authHandler.Login)
	auth.Post("/google/login", r.authHandler.GoogleLogin)
	auth.Get("/token", sessionMiddleware.ValidateSession(), r.authHandler.RefreshToken)
	auth.Post("/register", r.authHandler.Register)

	profile := v1.Group("/profile")
	profile.Get("/info", authMiddleware.Authenticate(), r.profileHandler.GetProfileInfo)
	profile.Patch("/info", authMiddleware.Authenticate(), r.profileHandler.UpdateOwnProfile)
	profile.Patch("/upload/image", authMiddleware.Authenticate(), r.profileHandler.UpdateOwnProfileImage)
	profile.Delete("/upload/image", authMiddleware.Authenticate(), r.profileHandler.DeleteOwnProfileImage)

	address := v1.Group("/address")
	address.Use(authMiddleware.Authenticate())
	address.Get("/", r.addressHandler.FindAddressPagination)
	address.Post("/", r.addressHandler.CreateAddress)
	address.Put("/:address_id", r.addressHandler.UpdateAddress)
	address.Delete("/:address_id", r.addressHandler.DeleteOwnAddress)

	store := v1.Group("/store")
	store.Use(authMiddleware.Authenticate())
	store.Get("/recommendations", r.storeHandler.GetRecommendations)
	store.Get("/info", r.storeHandler.OwnStoreDetail)
	store.Get("/detail/:store_id", r.storeHandler.GetStoreDetail)
	store.Get("/", r.storeHandler.FindStorePagination)
	store.Post("/", r.storeHandler.CreateOwnStore)
	store.Put("/", r.storeHandler.UpdateOwnStoreDetail)
	store.Patch("/upload/image", r.storeHandler.UpdateOwnStoreImage)
	store.Delete("/upload/image", r.storeHandler.DeleteOwnStoreImage)
	store.Delete("/", r.storeHandler.DeleteOwnStore)

	storeAdmin := v1.Group("/store")
	storeAdmin.Use(permissionMiddleware.RequireRoles(constants.RoleAdmin))
	storeAdmin.Patch("/:store_id/verify", r.storeHandler.AdminUpdateVerifyStatus)
	storeAdmin.Delete("/:store_id", r.storeHandler.AdminDeleteStore)

	rider := v1.Group("/rider")
	rider.Use(authMiddleware.Authenticate())
	rider.Get("/info", r.riderHandler.GetRiderInfo)
	rider.Patch("/upload/image", r.riderHandler.UpdateOwnRiderProfileImage)
	rider.Delete("/upload/image", r.riderHandler.DeleteOwnRiderProfileImage)
	rider.Post("/", r.riderHandler.CreateRider)

	riderAdmin := v1.Group("/rider")
	riderAdmin.Use(permissionMiddleware.RequireRoles(constants.RoleAdmin))
	riderAdmin.Patch("/:rider_id/verify", r.riderHandler.AdminUpdateVerifyStatus)

	admin := v1.Group("/admin")
	admin.Use(permissionMiddleware.RequireRoles(constants.RoleAdmin))
	admin.Post("/recommendation/train", r.recommendationHandler.TriggerTrain)
	admin.Get("/info", r.adminDirectoryHandler.GetMyAdminInfo)
	admin.Patch("/info", r.adminDirectoryHandler.UpdateMyAdminProfile)
	admin.Patch("/profile", r.adminDirectoryHandler.UpdateMyAdminProfile)
	admin.Patch("/profile/upload/image", r.adminDirectoryHandler.UpdateMyAdminProfileImage)
	admin.Delete("/profile/upload/image", r.adminDirectoryHandler.DeleteMyAdminProfileImage)
	admin.Get("/users", r.adminDirectoryHandler.ListUsers)
	admin.Get("/stores", r.adminDirectoryHandler.ListStores)
	admin.Get("/riders", r.adminDirectoryHandler.ListRiders)
	admin.Get("/admins", r.adminDirectoryHandler.ListAdmins)
	admin.Get("/behavior-score-events/deductions", r.behaviorScoreAdminHandler.FindBehaviorScoreDeductionLogsPagination)

	storeCategory := v1.Group("/category-store")
	storeCategory.Use(authMiddleware.Authenticate())
	storeCategory.Get("/", r.storeCategoryHandler.ListStoreCategories)

	storeCategoryAdmin := v1.Group("/category-store")
	storeCategoryAdmin.Use(permissionMiddleware.RequireRoles(constants.RoleAdmin))
	storeCategoryAdmin.Post("/", r.storeCategoryHandler.CreateStoreCategory)
	storeCategoryAdmin.Put("/:store_category_id", r.storeCategoryHandler.UpdateStoreCategory)
	storeCategoryAdmin.Delete("/:store_category_id", r.storeCategoryHandler.DeleteStoreCategory)

	menu := v1.Group("/menu")
	menu.Use(authMiddleware.Authenticate())
	menu.Get("/", r.menuHandler.GetOwnMenus)
	menu.Get("/recommendations", r.menuHandler.GetRecommendations)
	menu.Get("/detail/:menu_id", r.menuHandler.GetMenuDetail)
	menu.Get("store/:store_id", r.menuHandler.GetAllMenuInStore)
	menu.Post("/", r.menuHandler.CreateMenu)
	menu.Patch("/:menu_id/upload/image", r.menuHandler.UpdateMenuImage)
	menu.Put("/:menu_id", r.menuHandler.UpdateMenu)
	menu.Delete("/:menu_id", r.menuHandler.DeleteMenu)

	favouriteStore := v1.Group("/favorite/store")
	favouriteStore.Use(authMiddleware.Authenticate())
	favouriteStore.Get("/", r.favouriteStoreHandler.FindOwnFavouriteStorePagination)
	favouriteStore.Get("/list", r.favouriteStoreHandler.FindOwnFavouriteStoreList)
	favouriteStore.Post("/", r.favouriteStoreHandler.CreateOwnFavouriteStore)
	favouriteStore.Delete("/:store_id", r.favouriteStoreHandler.DeleteMyFavoriteStore)

	cart := v1.Group("/cart")
	cart.Use(authMiddleware.Authenticate())
	cart.Get("/", r.cartHandler.ListInCart)
	cart.Post("/", r.cartHandler.AddItemToCart)
	cart.Get("/:cart_id", r.cartHandler.GetCartByID)
	cart.Put("/:cart_id", r.cartHandler.UpdateCart)
	cart.Delete("/:cart_id", r.cartHandler.DeleteCart)
	cart.Put("/item/:cart_item_id", r.cartHandler.UpdateCartItem)
	cart.Delete("/item/:cart_item_id", r.cartHandler.DeleteCartItem)

	order := v1.Group("/order")
	order.Use(authMiddleware.Authenticate())
	order.Post("/cart/:cart_id", r.orderHandler.CreateOrder)
	order.Get("/history", r.orderHandler.GetOrderHistory)
	order.Get("/:order_id/behavior/events", r.orderHandler.GetOrderBehaviorEvents)
	order.Get("/:order_id/report/behavior/options", r.orderHandler.GetOrderReportBehaviorOptions)
	order.Get("/:order_id/cancel/behavior/options", r.orderHandler.GetOrderCancelBehaviorOptions)
	order.Get("/:order_id", r.orderHandler.GetOrderDetail)
	order.Post("/:order_id/behavior/report", r.orderHandler.ReportOrderStoreBehavior)
	order.Patch("/:order_id/status", r.orderHandler.UpdateOrderStatus)
	order.Patch("/:order_id/rider/location", r.orderHandler.UpdateRiderLocation)

	review := v1.Group("/review", authMiddleware.Authenticate())
	review.Get("/store/:store_id", r.reviewHandler.FindStoreReviewPagination)
	review.Post("/store/order/:order_id", r.reviewHandler.CreateStoreReview)
	review.Post("/rider/order/:order_id", r.reviewHandler.CreateRiderReview)

	notification := v1.Group("/notifications", authMiddleware.Authenticate())
	notification.Get("/", r.notificationHandler.FindNotificationPagination)
	notification.Post("/mark-read/:notification_id", r.notificationHandler.MarkRead)
	notification.Post("/mark-all-read", r.notificationHandler.MarkAllRead)

}
