package main

import (
	"context"
	"log"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/doquangtan/socketio/v4"
	"github.com/robfig/cron/v3"
	usecaseimpl "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase/impl"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/config"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database/migration"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/ws"
)

func main() {
	// Load configuration
	cfg, err := config.LoadConfig()
	if err != nil {
		log.Fatalf("Failed to load configuration: %v", err)
	}

	// Initialize database
	db, err := database.NewDatabase(&cfg.Database)
	if err != nil {
		log.Fatalf("Failed to connect to database: %v", err)
	}
	defer db.Close()

	log.Println("✅ Database connection established successfully!")

	// Run database migrations
	log.Println("🔄 Running database migrations...")

	if err := migration.MigrateAllEntities(db.GetDB()); err != nil {
		log.Fatalf("Failed to run migrations: %v", err)
	}
	log.Println("✅ Database migrations completed successfully!")

	// Create Socket.IO server first (needed for wsService)
	sioServer := socketio.New()

	// Initialize repositories (Infrastructure Layer)
	userRepo := repository.NewUserRepository(db.GetDB())
	adminRepo := repository.NewAdminRepositoryImpl(db.GetDB())
	profileRepo := repository.NewProfileRepository(db.GetDB())
	storeRepo := repository.NewStoreRepositoryImpl(db.GetDB())
	riderRepo := repository.NewRiderRepositoryImpl(db.GetDB())
	riderDocumentRepo := repository.NewRiderDocumentRepositoryImpl(db.GetDB())
	storeCategoryRepo := repository.NewStoreCategoryRepositoryImpl(db.GetDB())
	storeCategoryAssignRepo := repository.NewStoreCategoryAssignmentRepositoryImpl(db.GetDB())
	openTimeRepo := repository.NewOpenTimeRepositoryImpl(db.GetDB())
	meneRepo := repository.NewMenuRepositoryImpl(db.GetDB())
	foodCategoryRepo := repository.NewFoodCategoryRepositoryImpl(db.GetDB())
	attributeRepo := repository.NewAttributeRepositoryImpl(db.GetDB())
	attributeValueRepo := repository.NewAttributeValueRepositoryImpl(db.GetDB())
	favouriteStoreRepo := repository.NewFavouriteStoreRepositoryImpl(db.GetDB())
	cartRepo := repository.NewCartRepositoryImpl(db.GetDB())
	cartItemRepo := repository.NewCartItemRepositoryImpl(db.GetDB())
	cartItemAttrValueRepo := repository.NewCartItemAttributeValueRepositoryImpl(db.GetDB())
	menuRepo := repository.NewMenuRepositoryImpl(db.GetDB())
	addressRepo := repository.NewAddressRepositoryImpl(db.GetDB())
	orderRepo := repository.NewOrderRepositoryImpl(db.GetDB())
	orderItemRepo := repository.NewOrderItemRepositoryImpl(db.GetDB())
	orderJobOfferRepo := repository.NewOrderJobOfferRepositoryImpl(db.GetDB())
	notificationRepo := repository.NewNotificationRepositoryImpl(db.GetDB())
	storeReviewRepo := repository.NewStoreReviewRepositoryImpl(db.GetDB())
	riderReviewRepo := repository.NewRiderReviewRepositoryImpl(db.GetDB())
	behaviorScoreEventRepo := repository.NewBehaviorScoreEventRepositoryImpl(db.GetDB())

	// Initialize services (Infrastructure Layer)
	jwtService := service.NewJWTServiceImpl(
		cfg.JWTConfig.AccessTokenSecret,
		cfg.JWTConfig.RefreshTokenSecret,
		cfg.JWTConfig.AccessTokenExpiry,
		cfg.JWTConfig.RefreshTokenExpiry,
		cfg.JWTConfig.Issuer,
	)
	argonService := service.NewArgonServiceImpl()
	googleService := service.NewGoogleOAuthServiceImpl(&cfg.GoogleOAuth)
	txManager := database.NewGormTransactionManager(db.GetDB())

	// Initialize MinIO client service
	minioClient, err := service.NewMinioClientServiceImpl(&cfg.MinIO)
	if err != nil {
		log.Fatalf("Failed to initialize MinIO client: %v", err)
	}
	log.Println("✅ MinIO client initialized successfully!")

	// Create WebSocket service with the socketio server instance
	wsService := service.NewWebSocketServiceImpl(
		sioServer,
		orderRepo,
	)

	// Recommendation service client (used by menu/store usecases and recommendation usecase)
	recommendationService := service.NewRecommendationServiceHTTPClient(&cfg.RecommendationService)

	// Initialize usecase (Application Layer)
	defaultSystemUsecase := usecaseimpl.NewDefaultSystemUsecaseImpl(
		argonService,
		cfg.DefaultSystem,
		userRepo,
		profileRepo,
		adminRepo,
		storeCategoryRepo,
	)
	authUsecase := usecaseimpl.NewAuthUsecaseImpl(
		userRepo,
		profileRepo,
		adminRepo,
		storeRepo,
		riderRepo,
		txManager,
		argonService,
		jwtService,
		googleService,
		minioClient,
	)
	profileUsecase := usecaseimpl.NewProfileUsecaseImpl(profileRepo, minioClient)
	notificationUsecase := usecaseimpl.NewNotificationUsecaseImpl(notificationRepo, wsService)
	storeUsecase := usecaseimpl.NewStoreUsecaseImpl(
		storeRepo,
		profileRepo,
		storeCategoryRepo,
		storeCategoryAssignRepo,
		openTimeRepo,
		storeReviewRepo,
		txManager,
		minioClient,
		recommendationService,
		notificationUsecase,
		adminRepo,
	)
	menuUsecase := usecaseimpl.NewMenuUsecaseImpl(
		meneRepo,
		attributeRepo,
		attributeValueRepo,
		storeRepo,
		foodCategoryRepo,
		profileRepo,
		cartRepo,
		cartItemRepo,
		cartItemAttrValueRepo,
		txManager,
		minioClient,
		recommendationService,
	)
	favouriteStoreUsecase := usecaseimpl.NewFavouriteStoreUsecaseImpl(
		favouriteStoreRepo,
		storeRepo,
	)
	cartUsecase := usecaseimpl.NewCartUsecaseImpl(
		cartRepo,
		cartItemRepo,
		cartItemAttrValueRepo,
		attributeRepo,
		attributeValueRepo,
		menuRepo,
		txManager,
	)
	addressUsecase := usecaseimpl.NewAddressUsecaseImpl(addressRepo)
	behaviorScoreUsecase := usecaseimpl.NewBehaviorScoreUsecaseImpl(behaviorScoreEventRepo, profileRepo, riderRepo, storeRepo, txManager)
	orderUsecase := usecaseimpl.NewOrderRepositoryImpl(
		orderRepo,
		orderItemRepo,
		storeRepo,
		riderRepo,
		menuRepo,
		profileRepo,
		cartRepo,
		cartItemRepo,
		riderReviewRepo,
		txManager,
		wsService,
		notificationUsecase,
		behaviorScoreUsecase,
		orderJobOfferRepo,
		storeReviewRepo,
	)
	var orderUsecaseImpl *usecaseimpl.OrderUsecaseImpl
	// Recover pending-accept and finding job-offer timers after restart
	if impl, ok := orderUsecase.(*usecaseimpl.OrderUsecaseImpl); ok {
		orderUsecaseImpl = impl
		ctx := context.Background()
		orderUsecaseImpl.RecoverPendingAcceptTimers(ctx)
		orderUsecaseImpl.RecoverFindingJobOffers(ctx)
	}
	reviewUsecase := usecaseimpl.NewReviewUsecaseImpl(orderRepo, storeRepo, storeReviewRepo, riderReviewRepo, riderRepo, txManager)
	riderUsecase := usecaseimpl.NewRiderUsecaseImpl(riderRepo, riderDocumentRepo, orderRepo, minioClient, notificationUsecase, adminRepo)

	// Initialize Parquet serializer (no DB access)
	parquetExportService := service.NewParquetExportServiceImpl()

	// Initialize recommendation usecase
	recommendationUsecase := usecaseimpl.NewRecommendationUsecaseImpl(
		orderRepo,
		orderItemRepo,
		profileRepo,
		menuRepo,
		storeRepo,
		minioClient,
		parquetExportService,
		recommendationService,
	)
	adminDirectoryUsecase := usecaseimpl.NewAdminDirectoryUsecaseImpl(
		userRepo,
		storeRepo,
		riderRepo,
		adminRepo,
		minioClient,
	)
	storeCategoryUsecase := usecaseimpl.NewStoreCategoryUsecaseImpl(
		storeCategoryRepo,
		adminRepo,
	)

	// Initialize middleware
	sessionMiddleware := middleware.NewSessionMiddleware(authUsecase)
	authMiddleware := middleware.NewAuthMiddleware(jwtService)
	permissionMiddleware := middleware.NewPermissionMiddleware(jwtService)

	// Initialize WebSocket server with all dependencies
	wsServer := ws.NewWebSocketServer(
		sioServer,
		jwtService,
		authUsecase,
		profileUsecase,
		orderUsecase,
		notificationUsecase,
		riderUsecase,
		wsService,
		cfg,
	)

	// Initialize HTTP server
	httpServer := http.NewHTTPServer(
		authUsecase,
		profileUsecase,
		sessionMiddleware,
		authMiddleware,
		permissionMiddleware,
		storeUsecase,
		menuUsecase,
		favouriteStoreUsecase,
		cartUsecase,
		addressUsecase,
		orderUsecase,
		reviewUsecase,
		notificationUsecase,
		recommendationUsecase,
		riderUsecase,
		adminDirectoryUsecase,
		storeCategoryUsecase,
		behaviorScoreUsecase,
		minioClient,
		jwtService,
		cfg,
	)

	// Initialize default system
	go func() {
		ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
		defer cancel()

		// Wait a bit for services to be ready
		time.Sleep(2 * time.Second)

		if err := defaultSystemUsecase.SetDefaultSystem(ctx); err != nil {
			log.Printf("⚠️  Warning: Failed to initialize default system: %v", err)
			return
		}
	}()

	// Initialize and start cronjob scheduler for Parquet export
	loc, locErr := time.LoadLocation("Asia/Bangkok")
	if locErr != nil {
		log.Printf("⚠️  Warning: failed to load Asia/Bangkok timezone, fallback to UTC: %v", locErr)
		loc = time.UTC
	}
	c := cron.New(cron.WithLocation(loc))

	// Schedule dataset upload & train to run every day at 2:00 AM (Asia/Bangkok)
	_, err = c.AddFunc("0 2 * * *", func() {
		log.Println("🔄 Starting scheduled UploadAndTrainNewModel...")
		ctx := context.Background()
		if runErr := recommendationUsecase.UploadAndTrainNewModel(ctx); runErr != nil {
			log.Printf("❌ Scheduled UploadAndTrainNewModel failed: %v", runErr)
		} else {
			log.Println("✅ Scheduled UploadAndTrainNewModel completed successfully")
		}
	})
	if err != nil {
		log.Fatalf("Failed to schedule CSV export cronjob: %v", err)
	}

	// Schedule behavior ban expiry: reset score to 60 when ban period ends (every hour)
	_, err = c.AddFunc("0 * * * *", func() {
		log.Println("🔄 Starting scheduled ProcessExpiredBans...")
		ctx := context.Background()
		if runErr := behaviorScoreUsecase.ProcessExpiredBans(ctx); runErr != nil {
			log.Printf("❌ Scheduled ProcessExpiredBans failed: %v", runErr)
		} else {
			log.Println("✅ Scheduled ProcessExpiredBans completed")
		}
	})
	if err != nil {
		log.Fatalf("Failed to schedule ProcessExpiredBans cronjob: %v", err)
	}
	// Schedule order timeout behavior penalties (every 5 minutes)
	_, err = c.AddFunc("*/5 * * * *", func() {
		if orderUsecaseImpl == nil {
			return
		}
		log.Println("🔄 Starting scheduled ProcessBehaviorTimeoutPenalties...")
		ctx := context.Background()
		orderUsecaseImpl.ProcessBehaviorTimeoutPenalties(ctx)
		log.Println("✅ Scheduled ProcessBehaviorTimeoutPenalties completed")
	})
	if err != nil {
		log.Fatalf("Failed to schedule ProcessBehaviorTimeoutPenalties cronjob: %v", err)
	}

	c.Start()
	log.Println("✅ Recommendation dataset cronjob scheduled (runs daily at 2:00 AM UTC)")
	log.Println("✅ ProcessExpiredBans cronjob scheduled (runs every hour)")
	defer c.Stop()

	// Start HTTP server
	go func() {
		if err := httpServer.Start(); err != nil {
			log.Fatalf("Failed to start HTTP server: %v", err)
		}
	}()

	// Start WebSocket server on separate HTTP server
	go func() {
		if err := wsServer.Start(); err != nil {
			log.Fatalf("Failed to start WebSocket server: %v", err)
		}
	}()

	// Wait for interrupt signal to gracefully shutdown the server
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit

	log.Println("🛑 Shutting down server...")

	// Stop WebSocket server
	if err := wsServer.Stop(); err != nil {
		log.Printf("❌ Failed to stop WebSocket server: %v", err)
	}

	// Stop HTTP server
	if err := httpServer.Stop(); err != nil {
		log.Printf("❌ Failed to stop HTTP server: %v", err)
	}

	log.Println("✅ Server stopped successfully")
}
