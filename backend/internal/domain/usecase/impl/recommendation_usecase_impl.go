package usecase

import (
	"context"
	"fmt"
	"log"
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
)

type RecommendationUsecaseImpl struct {
	orderRepo      repository.OrderRepository
	orderItemRepo  repository.OrderItemRepository
	profileRepo    repository.ProfileRepository
	menuRepo       repository.MenuRepository
	storeRepo      repository.StoreRepository
	minioClient    service.MinIOClientService
	parquetService service.ParquetExportService
	recommendation service.RecommendationClientService
}

func NewRecommendationUsecaseImpl(
	orderRepo repository.OrderRepository,
	orderItemRepo repository.OrderItemRepository,
	profileRepo repository.ProfileRepository,
	menuRepo repository.MenuRepository,
	storeRepo repository.StoreRepository,
	minioClient service.MinIOClientService,
	parquetService service.ParquetExportService,
	recommendation service.RecommendationClientService,
) usecase.RecommendationUsecase {
	return &RecommendationUsecaseImpl{
		orderRepo:      orderRepo,
		orderItemRepo:  orderItemRepo,
		profileRepo:    profileRepo,
		menuRepo:       menuRepo,
		storeRepo:      storeRepo,
		minioClient:    minioClient,
		parquetService: parquetService,
		recommendation: recommendation,
	}
}

func (u *RecommendationUsecaseImpl) UploadAndTrainNewModel(ctx context.Context) error {
	timestamp := time.Now().UTC().Format("20060102_150405")
	prefix := fmt.Sprintf("recommendation_dataset/%s", timestamp)

	type dataset struct {
		filename    string
		contentType string
		buildFn     func(context.Context) ([]byte, error)
	}

	datasets := []dataset{
		{
			filename:    fmt.Sprintf("raw_orders_%s.parquet", timestamp),
			contentType: "application/x-parquet",
			buildFn: func(ctx context.Context) ([]byte, error) {
				orders, err := u.orderRepo.ListCompletedOrders(ctx)
				if err != nil {
					return nil, err
				}
				rows := make([]model.OrderExportRow, 0, len(orders))
				for _, o := range orders {
					rows = append(rows, model.OrderExportRow{
						OrderID:    o.OrderID,
						UserID:     o.ProfileID.String(),
						StoreID:    o.StoreID,
						CreatedAt:  o.CreatedAt.UTC().UnixMilli(),
						TotalPrice: o.TotalPrice,
						Status:     string(o.Status),
					})
				}
				return u.parquetService.OrdersToParquet(rows)
			},
		},
		{
			filename:    fmt.Sprintf("raw_order_items_%s.parquet", timestamp),
			contentType: "application/x-parquet",
			buildFn: func(ctx context.Context) ([]byte, error) {
				orders, err := u.orderRepo.ListCompletedOrders(ctx)
				if err != nil {
					return nil, err
				}
				orderIDs := make([]int64, 0, len(orders))
				for _, o := range orders {
					orderIDs = append(orderIDs, o.OrderID)
				}

				items, err := u.orderItemRepo.ListOrderItemsByOrderIDs(ctx, orderIDs)
				if err != nil {
					return nil, err
				}
				rows := make([]model.OrderItemExportRow, 0, len(items))
				for _, it := range items {
					rows = append(rows, model.OrderItemExportRow{
						OrderItemID:     it.OrderItemID,
						OrderID:         it.OrderID,
						MenuID:          it.MenuID,
						Quantity:        it.Quantity,
						PriceAtPurchase: it.PriceAtPurchase,
					})
				}
				return u.parquetService.OrderItemsToParquet(rows)
			},
		},
		{
			filename:    fmt.Sprintf("raw_users_%s.parquet", timestamp),
			contentType: "application/x-parquet",
			buildFn: func(ctx context.Context) ([]byte, error) {
				profiles, err := u.profileRepo.ListActiveProfiles(ctx)
				if err != nil {
					return nil, err
				}
				rows := make([]model.UserExportRow, 0, len(profiles))
				for _, p := range profiles {
					var gender *string
					if p.Gender != nil {
						g := string(*p.Gender)
						gender = &g
					}
					var dob *string
					if p.DOB != nil {
						d := p.DOB.Format("2006-01-02")
						dob = &d
					}
					rows = append(rows, model.UserExportRow{
						UserID:      p.ProfileID.String(),
						Gender:      gender,
						DateOfBirth: dob,
					})
				}
				return u.parquetService.UsersToParquet(rows)
			},
		},
		{
			filename:    fmt.Sprintf("raw_menus_%s.parquet", timestamp),
			contentType: "application/x-parquet",
			buildFn: func(ctx context.Context) ([]byte, error) {
				menus, err := u.menuRepo.ListActiveMenusWithCategory(ctx)
				if err != nil {
					return nil, err
				}
				rows := make([]model.MenuExportRow, 0, len(menus))
				for _, m := range menus {
					var categoryName *string
					if m.FoodCategory != nil {
						cn := m.FoodCategory.FoodCategoryName
						categoryName = &cn
					}
					rows = append(rows, model.MenuExportRow{
						MenuID:       m.MenuID,
						StoreID:      m.StoreID,
						Name:         m.Name,
						Price:        m.Price,
						CategoryName: categoryName,
						IsActive:     m.Active,
					})
				}
				return u.parquetService.MenusToParquet(rows)
			},
		},
		{
			filename:    fmt.Sprintf("raw_stores_%s.parquet", timestamp),
			contentType: "application/x-parquet",
			buildFn: func(ctx context.Context) ([]byte, error) {
				stores, err := u.storeRepo.ListActiveStores(ctx)
				if err != nil {
					return nil, err
				}
				rows := make([]model.StoreExportRow, 0, len(stores))
				for _, s := range stores {
					rows = append(rows, model.StoreExportRow{
						StoreID:   s.StoreID,
						Latitude:  s.Latitude,
						Longitude: s.Longitude,
						Rating:    s.Rating,
					})
				}
				return u.parquetService.StoresToParquet(rows)
			},
		},
	}

	// 1) Build all parquet blobs first (ensure a complete set before uploading).
	uploadFiles := make([]service.DatasetUploadFile, 0, len(datasets))
	for _, ds := range datasets {
		log.Printf("🔄 Building dataset: %s", ds.filename)
		data, err := ds.buildFn(ctx)
		if err != nil {
			return fmt.Errorf("build %s: %w", ds.filename, err)
		}
		uploadFiles = append(uploadFiles, service.DatasetUploadFile{
			Filename:    ds.filename,
			ContentType: ds.contentType,
			Data:        data,
		})
	}

	// 2) Upload to MinIO (still stored individually by key).
	for _, f := range uploadFiles {
		minioKey := fmt.Sprintf("%s/%s", prefix, f.Filename)
		if _, err := u.minioClient.UploadFile(ctx, minioKey, f.Data, f.ContentType); err != nil {
			return fmt.Errorf("upload to minio %s: %w", minioKey, err)
		}
		log.Printf("✅ Uploaded dataset to minio: %s (key: %s)", f.Filename, minioKey)
	}

	// 3) Upload full set to recommendation service in ONE request (auto-train by default).
	if err := u.recommendation.UploadDatasetBatch(ctx, uploadFiles, true); err != nil {
		return fmt.Errorf("upload dataset batch: %w", err)
	}

	log.Printf("✅ UploadAndTrainNewModel completed successfully (prefix=%s)", prefix)
	return nil
}
