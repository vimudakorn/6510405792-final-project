// Seed populates the database with mock data for recommendation training.
// The data aligns with what the recommendation export uses: ListCompletedOrders,
// ListOrderItemsByOrderIDs, ListActiveProfiles, ListActiveMenusWithCategory,
// ListActiveStores. Use the same DB config as the server.
//
// Run from project root: go run ./cmd/seed
//
// Required env (same as server): DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_NAME.
// If a .env file exists in the current directory, it is loaded automatically.
//
// When the database is run via docker-compose (see docker-compose.yaml), use the
// same .env as the stack. Run seed on the host (not inside a container) with
// DB_HOST=localhost so it connects to the published port 5432.
//
// Optional: SEED_CLEAR_FIRST=true to delete existing recommendation-related data
// (order_items, orders, menus, stores, profiles, food_categories) before seeding.
package main

import (
	"context"
	"fmt"
	"log"
	"math/rand"
	"os"
	"time"

	"github.com/google/uuid"
	"github.com/joho/godotenv"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	domainrepo "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/config"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database/migration"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
	"gorm.io/gorm"
)

func main() {
	_ = godotenv.Load()
	// When DB is in docker-compose, .env often has DB_HOST=postgres. From the host
	// that hostname does not resolve; use localhost to hit the published port.
	if os.Getenv("DB_HOST") == "postgres" {
		os.Setenv("DB_HOST", "localhost")
	}

	cfg, err := config.LoadConfig()
	if err != nil {
		log.Fatalf("Failed to load configuration: %v", err)
	}

	db, err := database.NewDatabase(&cfg.Database)
	if err != nil {
		log.Fatalf("Failed to connect to database: %v", err)
	}
	defer db.Close()

	log.Println("Database connection established.")

	if err := migration.MigrateAllEntities(db.GetDB()); err != nil {
		log.Fatalf("Failed to run migrations: %v", err)
	}
	log.Println("Migrations completed.")

	gormDB := db.GetDB()
	ctx := context.Background()

	if os.Getenv("SEED_CLEAR_FIRST") == "true" {
		if err := clearRecommendationData(gormDB); err != nil {
			log.Fatalf("Failed to clear data: %v", err)
		}
		log.Println("Cleared existing recommendation-related data.")
	} else {
		var count int64
		if err := gormDB.WithContext(ctx).Model(&entity.Order{}).Where("status = ?", types.OrderStatusTypeCompleted).Count(&count).Error; err != nil {
			log.Fatalf("Failed to check existing orders: %v", err)
		}
		if count > 0 {
			log.Printf("Found %d completed orders; skipping seed (set SEED_CLEAR_FIRST=true to clear and re-seed).", count)
			return
		}
	}

	profileRepo := repository.NewProfileRepository(gormDB)
	storeRepo := repository.NewStoreRepositoryImpl(gormDB)
	foodCategoryRepo := repository.NewFoodCategoryRepositoryImpl(gormDB)
	menuRepo := repository.NewMenuRepositoryImpl(gormDB)
	orderRepo := repository.NewOrderRepositoryImpl(gormDB)
	orderItemRepo := repository.NewOrderItemRepositoryImpl(gormDB)

	if err := runSeed(ctx, runSeedDeps{
		profileRepo:       profileRepo,
		storeRepo:         storeRepo,
		foodCategoryRepo:  foodCategoryRepo,
		menuRepo:          menuRepo,
		orderRepo:         orderRepo,
		orderItemRepo:     orderItemRepo,
	}); err != nil {
		log.Fatalf("Seed failed: %v", err)
	}

	log.Println("Seed completed successfully.")
}

type runSeedDeps struct {
	profileRepo      domainrepo.ProfileRepository
	storeRepo        domainrepo.StoreRepository
	foodCategoryRepo domainrepo.FoodCategoryRepository
	menuRepo         domainrepo.MenuRepository
	orderRepo        domainrepo.OrderRepository
	orderItemRepo    domainrepo.OrderItemRepository
}

func runSeed(ctx context.Context, d runSeedDeps) error {
	rng := rand.New(rand.NewSource(42))

	// 1. Profiles — many users for diversity and accuracy testing
	profiles, err := seedProfiles(ctx, d.profileRepo, rng, 30)
	if err != nil {
		return fmt.Errorf("seed profiles: %w", err)
	}
	log.Printf("Created %d profiles.", len(profiles))

	// 2. Stores — more restaurants for variety
	stores, err := seedStores(ctx, d.storeRepo, profiles, rng, 12)
	if err != nil {
		return fmt.Errorf("seed stores: %w", err)
	}
	log.Printf("Created %d stores.", len(stores))

	// 3. FoodCategory — more categories for cold start / filters
	categories, err := seedFoodCategories(ctx, d.foodCategoryRepo, rng, 6)
	if err != nil {
		return fmt.Errorf("seed food categories: %w", err)
	}
	log.Printf("Created %d food categories.", len(categories))

	// 4. Menus — more items per store for recommendations
	menusByStore, err := seedMenus(ctx, d.menuRepo, stores, categories, rng, 60)
	if err != nil {
		return fmt.Errorf("seed menus: %w", err)
	}
	totalMenus := 0
	for _, menus := range menusByStore {
		totalMenus += len(menus)
	}
	log.Printf("Created %d menus.", totalMenus)

	// 5. Orders — many interactions for training signal
	orders, err := seedOrders(ctx, d.orderRepo, profiles, stores, rng, 120)
	if err != nil {
		return fmt.Errorf("seed orders: %w", err)
	}
	log.Printf("Created %d orders.", len(orders))

	// 6. OrderItems (1–4 per order), menus must belong to order's store
	if err := seedOrderItems(ctx, d.orderRepo, d.orderItemRepo, orders, menusByStore, rng); err != nil {
		return fmt.Errorf("seed order items: %w", err)
	}
	log.Println("Created order items.")
	return nil
}

func seedProfiles(ctx context.Context, repo domainrepo.ProfileRepository, rng *rand.Rand, n int) ([]*entity.Profile, error) {
	firstNames := []string{"สมชาย", "สมหญิง", "วิชัย", "มานี", "ปิติ", "แดง", "สมศรี", "วิชาญ", "วรรณา", "ธนพล", "กัลยา", "อนุชา", "ดวงใจ", "ประเสริฐ", "ละมัย"}
	lastNames := []string{"ใจดี", "รักสวย", "มีเหตุผล", "ชอบกิน", "ขยัน", "มั่งมี", "เจริญ", "สุขใจ", "รื่นเริง", "มณี", "เพชร", "ศรีสุข", "วนิช", "พูนทรัพย์", "แก้ว"}
	genders := []types.GenderType{types.GenderTypeMale, types.GenderTypeFemale}
	out := make([]*entity.Profile, 0, n)
	for i := 0; i < n; i++ {
		pid := uuid.New()
		p := &entity.Profile{
			BaseEntity: database.BaseEntity{Active: true},
			ProfileID:  pid,
			FirstName:  firstNames[i%len(firstNames)],
			LastName:   lastNames[i%len(lastNames)],
			Email:      fmt.Sprintf("seed-user-%s@example.com", pid.String()[:8]),
		}
		if rng.Float32() < 0.7 {
			g := genders[rng.Intn(len(genders))]
			p.Gender = &g
		}
		if rng.Float32() < 0.5 {
			t := time.Date(1990+rng.Intn(20), time.Month(1+rng.Intn(12)), 1+rng.Intn(28), 0, 0, 0, 0, time.UTC)
			p.DOB = &t
		}
		if err := repo.Create(ctx, p); err != nil {
			return nil, err
		}
		out = append(out, p)
	}
	return out, nil
}

func seedStores(ctx context.Context, repo domainrepo.StoreRepository, profiles []*entity.Profile, rng *rand.Rand, n int) ([]*entity.Store, error) {
	names := []string{"ร้านอาหารสมบูรณ์", "ครัวคุณป้า", "ข้าวแกงหน้า office", "ขนมจีนบ้านนา", "ก๋วยเตี๋ยวเรือ", "สเต๊กเฮ้าส์", "พิต้า&สลัด", "ร้านน้ำชา", "ข้าวมันไก่", "อาหารตามสั่ง", "ข้าวหน้าเนื้อ", "สุกี้ buffet"}
	out := make([]*entity.Store, 0, n)
	for i := 0; i < n; i++ {
		owner := profiles[i%len(profiles)]
		s := &entity.Store{
			BaseEntity:  database.BaseEntity{Active: true},
			ProfileID:   owner.ProfileID,
			StoreType:   types.StoreTypeBoth,
			StoreStatus: types.StoreStatusOpen,
			StoreName:   names[i%len(names)] + fmt.Sprintf(" #%d", i+1),
			Address:     fmt.Sprintf("123 ถนนทดสอบ ตำบลทดสอบ %d", i+1),
			Latitude:    13.7 + float64(i)*0.01 + rng.Float64()*0.005,
			Longitude:   100.5 + float64(i)*0.01 + rng.Float64()*0.005,
			PhoneNumber: fmt.Sprintf("0812345%04d", i),
		}
		if rng.Float32() < 0.6 {
			rating := 3.5 + rng.Float64()*1.5
			s.Rating = &rating
		}
		if err := repo.Create(ctx, s); err != nil {
			return nil, err
		}
		out = append(out, s)
	}
	return out, nil
}

func seedFoodCategories(ctx context.Context, repo domainrepo.FoodCategoryRepository, rng *rand.Rand, n int) ([]*entity.FoodCategory, error) {
	names := []string{"ข้าว", "ก๋วยเตี๋ยว", "เครื่องดื่ม", "ของหวาน", "สลัด", "นานาชาติ"}
	out := make([]*entity.FoodCategory, 0, n)
	for i := 0; i < n; i++ {
		c := &entity.FoodCategory{
			FoodCategoryName: names[i%len(names)] + fmt.Sprintf("-%d", i+1),
		}
		if err := repo.CreateFoodCategory(ctx, c); err != nil {
			return nil, err
		}
		out = append(out, c)
	}
	return out, nil
}

func seedMenus(ctx context.Context, repo domainrepo.MenuRepository, stores []*entity.Store, categories []*entity.FoodCategory, rng *rand.Rand, total int) (map[int64][]*entity.Menu, error) {
	names := []string{"ข้าวผัด", "ผัดไทย", "ส้มตำ", "แกงเขียวหวาน", "น้ำเปล่า", "น้ำอัดลม", "ข้าวราดแกง", "ก๋วยเตี๋ยวเรือ", "ข้าวหมกไก่", "ผัดกะเพรา", "ต้มยำ", "ยำวุ้นเส้น", "แกงส้ม", "ข้าวขาหมู", "บะหมี่แห้ง", "กาแฟสด", "ชาเขียว", "สมูทตี้", "สเต๊กไก่", "สลัดซีฟู้ด"}
	menusByStore := make(map[int64][]*entity.Menu)
	perStore := (total + len(stores) - 1) / len(stores)
	if perStore < 1 {
		perStore = 1
	}
	for _, store := range stores {
		for j := 0; j < perStore && len(menusByStore[store.StoreID]) < perStore; j++ {
			m := &entity.Menu{
				BaseEntity:     database.BaseEntity{Active: true},
				StoreID:       store.StoreID,
				FoodCategoryID: categories[rng.Intn(len(categories))].FoodCategoryID,
				Name:          names[rng.Intn(len(names))] + fmt.Sprintf(" #%d", j+1),
				Price:         35 + float64(rng.Intn(80)),
				SalePrice:     35 + float64(rng.Intn(80)),
				IsSale:        true,
			}
			created, err := repo.CreateMenu(ctx, m)
			if err != nil {
				return nil, err
			}
			menusByStore[store.StoreID] = append(menusByStore[store.StoreID], created)
		}
	}
	return menusByStore, nil
}

func seedOrders(ctx context.Context, repo domainrepo.OrderRepository, profiles []*entity.Profile, stores []*entity.Store, rng *rand.Rand, n int) ([]*entity.Order, error) {
	out := make([]*entity.Order, 0, n)
	baseTime := time.Now().Add(-30 * 24 * time.Hour)
	for i := 0; i < n; i++ {
		profile := profiles[rng.Intn(len(profiles))]
		store := stores[rng.Intn(len(stores))]
		o := &entity.Order{
			BaseEntity:   database.BaseEntity{Active: true},
			ProfileID:    profile.ProfileID,
			StoreID:      store.StoreID,
			OrderType:    types.TransportTypeDelivery,
			TotalPrice:   0,
			Status:       types.OrderStatusTypeCompleted,
			PaymentType:  types.PaymentTypeCash,
			SnapshotStoreName:        store.StoreName,
			SnapshotStoreAddress:     store.Address,
			SnapshotStorePhoneNumber: store.PhoneNumber,
			SnapshotCustomerName:         profile.FirstName + " " + profile.LastName,
			SnapshotCustomerAddress:      "ที่อยู่ลูกค้า",
			SnapshotCustomerAddressName:  "บ้าน",
			SnapshotAddressNote:          nil,
			SnapshotCustomerLatitude:     store.Latitude + 0.01,
			SnapshotCustomerLongitude:    store.Longitude + 0.01,
		}
		o.CreatedAt = baseTime.Add(time.Duration(i*2) * time.Hour)
		if err := repo.CreateOrder(ctx, o); err != nil {
			return nil, err
		}
		out = append(out, o)
	}
	return out, nil
}

func seedOrderItems(ctx context.Context, orderRepo domainrepo.OrderRepository, orderItemRepo domainrepo.OrderItemRepository, orders []*entity.Order, menusByStore map[int64][]*entity.Menu, rng *rand.Rand) error {
	for _, o := range orders {
		menus := menusByStore[o.StoreID]
		if len(menus) == 0 {
			continue
		}
		nItems := 1 + rng.Intn(4)
		if nItems > len(menus) {
			nItems = len(menus)
		}
		var total float64
		for j := 0; j < nItems; j++ {
			m := menus[rng.Intn(len(menus))]
			qty := int64(1 + rng.Intn(2))
			priceAtPurchase := m.Price
			total += priceAtPurchase * float64(qty)
			item := &entity.OrderItem{
				BaseEntity:       database.BaseEntity{Active: true},
				OrderID:          o.OrderID,
				MenuID:           m.MenuID,
				Quantity:         qty,
				PriceAtPurchase:  priceAtPurchase,
				SnapshotMenuName: m.Name,
				SnapshotMenuPrice: m.Price,
			}
			if err := orderItemRepo.AddOrderItemToOrder(ctx, item); err != nil {
				return err
			}
		}
		if err := orderRepo.UpdateTotalPrice(ctx, o.OrderID, total); err != nil {
			return err
		}
	}
	return nil
}

func clearRecommendationData(db *gorm.DB) error {
	// Delete in reverse FK order: order_items -> orders -> menus -> stores -> profiles -> food_categories
	if err := db.Unscoped().Where("1 = 1").Delete(&entity.OrderItem{}).Error; err != nil {
		return err
	}
	if err := db.Unscoped().Where("1 = 1").Delete(&entity.Order{}).Error; err != nil {
		return err
	}
	if err := db.Unscoped().Where("1 = 1").Delete(&entity.Menu{}).Error; err != nil {
		return err
	}
	if err := db.Unscoped().Where("1 = 1").Delete(&entity.Store{}).Error; err != nil {
		return err
	}
	if err := db.Unscoped().Where("1 = 1").Delete(&entity.Profile{}).Error; err != nil {
		return err
	}
	if err := db.Unscoped().Where("1 = 1").Delete(&entity.FoodCategory{}).Error; err != nil {
		return err
	}
	return nil
}
