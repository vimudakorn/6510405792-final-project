package main

import (
	"context"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"log"
	"net"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/joho/godotenv"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	usecaseimpl "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase/impl"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/config"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database/migration"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database/repository"
	infraservice "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
	"gorm.io/gorm"
)

type payload struct {
	Meta struct {
		Mode string `json:"mode"`
	} `json:"meta"`
	Users   []dbUser   `json:"users"`
	Stores  []dbStore  `json:"stores"`
	Menus   []dbMenu   `json:"menus"`
	Orders  []dbOrder  `json:"orders"`
	Reviews []dbReview `json:"reviews"`
}

type dbUser struct {
	Code        string `json:"code"`
	Role        string `json:"role"`
	Email       string `json:"email"`
	Password    string `json:"password"`
	FirstName   string `json:"first_name"`
	LastName    string `json:"last_name"`
	Gender      string `json:"gender"`
	DOB         string `json:"dob"`
	PhoneNumber string `json:"phone_number"`
}

type dbOpenTime struct {
	DayOfWeek int64  `json:"day_of_week"`
	OpenTime  string `json:"open_time"`
	CloseTime string `json:"close_time"`
}

type dbStore struct {
	Code           string `json:"code"`
	OwnerCode      string `json:"owner_code"`
	StoreName      string `json:"store_name"`
	StoreType      string `json:"store_type"`
	StoreStatus    string `json:"store_status"`
	IsVerify       bool   `json:"is_verify"`
	StoreImagePath string `json:"store_image_path"`
	// StoreImageLocal: relative path under --assets-root (e.g. stores/foo.jpg). Requires --upload-images=true; replaces store_image_path with MinIO object key after upload.
	StoreImageLocal    string       `json:"store_image_local,omitempty"`
	Address            string       `json:"address"`
	Latitude           float64      `json:"latitude"`
	Longitude          float64      `json:"longitude"`
	PhoneNumber        string       `json:"phone_number"`
	StoreCategoryNames []string     `json:"store_category_names"`
	OpenTimes          []dbOpenTime `json:"open_times"`
}

type dbAttributeValue struct {
	Topic string  `json:"topic"`
	Price float64 `json:"price"`
}
type dbAttribute struct {
	Topic         string             `json:"topic"`
	IsRequired    bool               `json:"is_required"`
	IsMultiple    bool               `json:"is_multiple"`
	SelectedCount int64              `json:"selected_count"`
	Values        []dbAttributeValue `json:"values"`
}
type dbMenu struct {
	Code             string `json:"code"`
	StoreCode        string `json:"store_code"`
	FoodCategoryName string `json:"food_category_name"`
	Topic            string `json:"topic"`
	Name             string `json:"name"`
	Description      string `json:"description"`
	ImagePath        string `json:"image_path"`
	// ImageLocal: relative path under --assets-root (e.g. menus/latte.png). Requires --upload-images=true; replaces image_path with MinIO object key after upload.
	ImageLocal string        `json:"image_local,omitempty"`
	Price      float64       `json:"price"`
	Discount   float64       `json:"discount"`
	Stock      int64         `json:"stock"`
	Attributes []dbAttribute `json:"attributes"`
}

type dbOrderItem struct {
	MenuCode string `json:"menu_code"`
	Quantity int64  `json:"quantity"`
}
type dbOrder struct {
	Code                        string        `json:"code"`
	CustomerCode                string        `json:"customer_code"`
	StoreCode                   string        `json:"store_code"`
	OrderType                   string        `json:"order_type"`
	PaymentType                 string        `json:"payment_type"`
	Status                      string        `json:"status"`
	CreatedAt                   string        `json:"created_at"`
	CompletedAt                 string        `json:"completed_at"`
	TransportPrice              float64       `json:"transport_price"`
	SnapshotCustomerName        string        `json:"snapshot_customer_name"`
	SnapshotCustomerPhone       string        `json:"snapshot_customer_phone"`
	SnapshotCustomerAddress     string        `json:"snapshot_customer_address"`
	SnapshotCustomerAddressName string        `json:"snapshot_customer_address_name"`
	SnapshotCustomerLatitude    float64       `json:"snapshot_customer_latitude"`
	SnapshotCustomerLongitude   float64       `json:"snapshot_customer_longitude"`
	Items                       []dbOrderItem `json:"items"`
}

type dbReview struct {
	OrderCode string `json:"order_code"`
	Target    string `json:"target"`
	Rating    int64  `json:"rating"`
	Comment   string `json:"comment"`
	CreatedAt string `json:"created_at"`
}

func normalizeDayOfWeek(day int64) (int64, error) {
	if day == 0 {
		return 7, nil // legacy Sunday format
	}
	if day < 1 || day > 7 {
		return 0, fmt.Errorf("invalid day_of_week %d (expected 1..7, 1=Monday, 7=Sunday)", day)
	}
	return day, nil
}

// runningInDocker is true when this process runs inside a container (skip host-only env rewrites).
func runningInDocker() bool {
	_, err := os.Stat("/.dockerenv")
	return err == nil
}

// adjustEnvForHostCLI maps docker-compose service names to localhost when you run seed_db on the host
// (published ports). Inside Docker, leave env unchanged so postgres/minio hostnames still resolve.
func adjustEnvForHostCLI() {
	if runningInDocker() {
		return
	}
	if os.Getenv("DB_HOST") == "postgres" {
		os.Setenv("DB_HOST", "localhost")
	}
	ep := strings.TrimSpace(os.Getenv("MINIO_ENDPOINT"))
	if ep == "" {
		return
	}
	host, port, err := net.SplitHostPort(ep)
	if err != nil {
		return
	}
	if strings.EqualFold(host, "minio") {
		os.Setenv("MINIO_ENDPOINT", net.JoinHostPort("localhost", port))
	}
}

func main() {
	// Load .env from project root when present (same idea as cmd/seed); config only reads os.Getenv.
	_ = godotenv.Load()
	adjustEnvForHostCLI()

	in := flag.String("in", "seed/generated/db_seed_payload.json", "db seed payload json")
	clearFirst := flag.Bool("clear-first", false, "clear old seed-related data first")
	allowWrite := flag.Bool("allow-write", false, "required safety flag")
	allowEnv := flag.String("allow-env", "local", "allowed env values comma separated")
	defaultPassword := flag.String("default-password", "Seed@1234", "fallback password when payload password is empty")
	uploadImages := flag.Bool("upload-images", false, "upload store_image_local / image_local files to MinIO and store object keys")
	assetsRoot := flag.String("assets-root", "seed/raw", "root directory for local image paths (store_image_local, image_local)")
	trainAfterSeed := flag.Bool("train-after-seed", false, "after successful seed: export parquet to MinIO and trigger recommendation service train (same as cron / POST /admin/recommendation/train)")
	flag.Parse()

	if !*allowWrite {
		log.Fatal("refusing to run without --allow-write=true")
	}
	if err := verifyAllowedEnv(*allowEnv); err != nil {
		log.Fatalf("env guard failed: %v", err)
	}

	pl, err := loadPayload(*in)
	if err != nil {
		log.Fatalf("load payload: %v", err)
	}
	if err := preflightValidate(pl); err != nil {
		log.Fatalf("preflight failed: %v", err)
	}
	if payloadReferencesLocalImages(pl) && !*uploadImages {
		log.Fatal("payload uses store_image_local or image_local: run with --upload-images=true or remove those fields")
	}

	cfg, err := config.LoadConfig()
	if err != nil {
		log.Fatalf("load config: %v", err)
	}
	dbConn, err := database.NewDatabase(&cfg.Database)
	if err != nil {
		log.Fatalf("connect db: %v", err)
	}
	defer dbConn.Close()
	gdb := dbConn.GetDB()
	ctx := context.Background()

	if err := migration.MigrateAllEntities(gdb); err != nil {
		log.Fatalf("migrate: %v", err)
	}

	if *clearFirst {
		if err := clearSeedData(gdb); err != nil {
			log.Fatalf("clear data: %v", err)
		}
	}

	argonService := infraservice.NewArgonServiceImpl()

	var minioClient service.MinIOClientService
	if *uploadImages {
		mc, err := infraservice.NewMinioClientServiceImpl(&cfg.MinIO)
		if err != nil {
			log.Fatalf("minio client: %v", err)
		}
		minioClient = mc
	}

	if err := seedAll(ctx, gdb, pl, *defaultPassword, argonService, minioClient, *assetsRoot); err != nil {
		log.Fatalf("seed failed: %v", err)
	}
	if err := postValidate(gdb, pl); err != nil {
		log.Fatalf("post-validate failed: %v", err)
	}
	log.Println("seed_db completed successfully")

	if *trainAfterSeed {
		trainCtx, cancel := context.WithTimeout(context.Background(), 45*time.Minute)
		defer cancel()
		log.Println("starting recommendation dataset export and train (--train-after-seed)...")
		if err := runRecommendationTrain(trainCtx, gdb, cfg); err != nil {
			log.Fatalf("train-after-seed failed: %v", err)
		}
		log.Println("train-after-seed completed successfully")
	}
}

// runRecommendationTrain mirrors server cron UploadAndTrainNewModel: reads DB, builds parquet, uploads to MinIO, calls recommendation API with auto_train.
func runRecommendationTrain(ctx context.Context, gdb *gorm.DB, cfg *config.Config) error {
	minioClient, err := infraservice.NewMinioClientServiceImpl(&cfg.MinIO)
	if err != nil {
		return fmt.Errorf("minio client: %w", err)
	}
	recClient := infraservice.NewRecommendationServiceHTTPClient(&cfg.RecommendationService)
	parquetSvc := infraservice.NewParquetExportServiceImpl()
	orderRepo := repository.NewOrderRepositoryImpl(gdb)
	orderItemRepo := repository.NewOrderItemRepositoryImpl(gdb)
	profileRepo := repository.NewProfileRepository(gdb)
	menuRepo := repository.NewMenuRepositoryImpl(gdb)
	storeRepo := repository.NewStoreRepositoryImpl(gdb)
	u := usecaseimpl.NewRecommendationUsecaseImpl(
		orderRepo,
		orderItemRepo,
		profileRepo,
		menuRepo,
		storeRepo,
		minioClient,
		parquetSvc,
		recClient,
	)
	return u.UploadAndTrainNewModel(ctx)
}

func verifyAllowedEnv(allowEnv string) error {
	env := strings.ToLower(strings.TrimSpace(os.Getenv("APP_ENV")))
	if env == "" {
		env = strings.ToLower(strings.TrimSpace(os.Getenv("ENV")))
	}
	if env == "" {
		env = "local"
	}
	allowed := strings.Split(strings.ToLower(allowEnv), ",")
	for _, a := range allowed {
		a = strings.TrimSpace(a)
		if a == env {
			return nil
		}
		// APP_ENV=development is common; treat as equivalent to "dev" when the list allows dev (and vice versa).
		if (env == "development" && a == "dev") || (env == "dev" && a == "development") {
			return nil
		}
	}
	return fmt.Errorf("APP_ENV=%s not in allowed list %v", env, allowed)
}

func loadPayload(path string) (*payload, error) {
	raw, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}
	var p payload
	if err := json.Unmarshal(raw, &p); err != nil {
		return nil, err
	}
	if p.Meta.Mode != "db_direct" {
		return nil, errors.New("payload.meta.mode must be db_direct")
	}
	return &p, nil
}

func preflightValidate(p *payload) error {
	if len(p.Users) == 0 || len(p.Stores) == 0 || len(p.Menus) == 0 || len(p.Orders) == 0 {
		return errors.New("users/stores/menus/orders must not be empty")
	}
	seenEmail := map[string]struct{}{}
	seenCode := map[string]struct{}{}
	for _, u := range p.Users {
		if _, ok := seenEmail[strings.ToLower(u.Email)]; ok {
			return fmt.Errorf("duplicate user email: %s", u.Email)
		}
		if _, ok := seenCode[u.Code]; ok {
			return fmt.Errorf("duplicate user code: %s", u.Code)
		}
		seenEmail[strings.ToLower(u.Email)] = struct{}{}
		seenCode[u.Code] = struct{}{}
	}
	storeByCode := map[string]dbStore{}
	for _, s := range p.Stores {
		storeByCode[s.Code] = s
	}
	menuByCode := map[string]dbMenu{}
	for _, m := range p.Menus {
		if _, ok := storeByCode[m.StoreCode]; !ok {
			return fmt.Errorf("menu %s references unknown store %s", m.Code, m.StoreCode)
		}
		menuByCode[m.Code] = m
	}
	for _, o := range p.Orders {
		st, ok := storeByCode[o.StoreCode]
		if !ok {
			return fmt.Errorf("order %s unknown store %s", o.Code, o.StoreCode)
		}
		for _, it := range o.Items {
			m, ok := menuByCode[it.MenuCode]
			if !ok {
				return fmt.Errorf("order %s unknown menu %s", o.Code, it.MenuCode)
			}
			if m.StoreCode != st.Code {
				return fmt.Errorf("order %s has menu %s from different store", o.Code, it.MenuCode)
			}
		}
	}
	return nil
}

func clearSeedData(db *gorm.DB) error {
	del := []interface{}{
		&entity.StoreReview{},
		&entity.OrderItem{},
		&entity.Order{},
		&entity.AttributeValue{},
		&entity.Attribute{},
		&entity.Menu{},
		&entity.OpenTime{},
		&entity.StoreCategoryAssignment{},
		&entity.Store{},
		&entity.Admin{},
		&entity.User{},
		&entity.Profile{},
		&entity.StoreCategory{},
		&entity.FoodCategory{},
	}
	for _, m := range del {
		if err := db.Unscoped().Where("1 = 1").Delete(m).Error; err != nil {
			return err
		}
	}
	return nil
}

func payloadReferencesLocalImages(p *payload) bool {
	for _, s := range p.Stores {
		if strings.TrimSpace(s.StoreImageLocal) != "" {
			return true
		}
	}
	for _, m := range p.Menus {
		if strings.TrimSpace(m.ImageLocal) != "" {
			return true
		}
	}
	return false
}

func resolveAssetsRoot(root string) (string, error) {
	r := strings.TrimSpace(root)
	if r == "" {
		r = "seed/raw"
	}
	if filepath.IsAbs(r) {
		return filepath.Clean(r), nil
	}
	wd, err := os.Getwd()
	if err != nil {
		return "", err
	}
	return filepath.Clean(filepath.Join(wd, r)), nil
}

func contentTypeForImageFile(path string) string {
	switch strings.ToLower(filepath.Ext(path)) {
	case ".jpg", ".jpeg":
		return "image/jpeg"
	case ".png":
		return "image/png"
	case ".gif":
		return "image/gif"
	case ".webp":
		return "image/webp"
	default:
		return "application/octet-stream"
	}
}

func uploadSeedImage(ctx context.Context, minioClient service.MinIOClientService, assetsRoot, relPath, pathPrefix, profileUUID string) (string, error) {
	rel := strings.TrimSpace(filepath.ToSlash(relPath))
	if rel == "" || rel == "." {
		return "", errors.New("empty relative image path")
	}
	if strings.Contains(rel, "..") {
		return "", fmt.Errorf("invalid relative path %q", relPath)
	}
	full := filepath.Join(assetsRoot, filepath.FromSlash(rel))
	full = filepath.Clean(full)
	prefix := filepath.Clean(assetsRoot)
	if !strings.HasPrefix(full, prefix) {
		return "", fmt.Errorf("path escapes assets root: %q", relPath)
	}
	data, err := os.ReadFile(full)
	if err != nil {
		return "", fmt.Errorf("read image %s: %w", full, err)
	}
	base := filepath.Base(filepath.FromSlash(rel))
	key := utils.GenerateObjectKey(pathPrefix, profileUUID, base)
	if _, err := minioClient.UploadFile(ctx, key, data, contentTypeForImageFile(full)); err != nil {
		return "", err
	}
	return key, nil
}

func seedAll(ctx context.Context, db *gorm.DB, p *payload, defaultPassword string, argonService interface{ HashPassword(string) (string, error) }, minioClient service.MinIOClientService, assetsRoot string) error {
	absRoot, err := resolveAssetsRoot(assetsRoot)
	if err != nil {
		return err
	}
	return db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		profileIDByCode := map[string]uuid.UUID{}
		storeIDByCode := map[string]int64{}
		storeProfileByStoreCode := map[string]uuid.UUID{}
		menuIDByCode := map[string]int64{}
		orderIDByCode := map[string]int64{}
		categoryIDByName := map[string]int64{}
		foodCategoryIDByName := map[string]int64{}

		for _, u := range p.Users {
			pid := uuid.New()
			dob, _ := time.Parse("2006-01-02", u.DOB)
			g := types.GenderType(strings.ToLower(u.Gender))
			prof := entity.Profile{
				ProfileID:   pid,
				FirstName:   u.FirstName,
				LastName:    u.LastName,
				Email:       u.Email,
				PhoneNumber: u.PhoneNumber,
				DOB:         &dob,
				Gender:      &g,
				BaseEntity:  database.BaseEntity{Active: true},
			}
			if err := tx.Create(&prof).Error; err != nil {
				return err
			}
			rawPassword := strings.TrimSpace(u.Password)
			if rawPassword == "" {
				rawPassword = defaultPassword
			}
			hashedPassword, err := argonService.HashPassword(rawPassword)
			if err != nil {
				return err
			}
			email := u.Email
			user := entity.User{
				UserID:       uuid.New(),
				ProfileID:    &pid,
				Email:        &email,
				PasswordHash: &hashedPassword,
				BaseEntity:   database.BaseEntity{Active: true},
			}
			if err := tx.Create(&user).Error; err != nil {
				return err
			}
			if u.Role == "admin" {
				admin := entity.Admin{ProfileID: pid, BaseEntity: database.BaseEntity{Active: true}}
				if err := tx.Create(&admin).Error; err != nil {
					return err
				}
			}
			profileIDByCode[u.Code] = pid
		}

		// Reuse existing store categories by name (idempotent re-runs without clear-first)
		for _, s := range p.Stores {
			for _, name := range s.StoreCategoryNames {
				key := strings.TrimSpace(strings.ToLower(name))
				if _, ok := categoryIDByName[key]; ok {
					continue
				}
				cat, err := findOrCreateStoreCategory(tx, name)
				if err != nil {
					return err
				}
				categoryIDByName[key] = cat.StoreCategoryID
			}
		}

		// Reuse existing food categories by name (idempotent re-runs without clear-first)
		for _, m := range p.Menus {
			key := strings.TrimSpace(strings.ToLower(m.FoodCategoryName))
			if _, ok := foodCategoryIDByName[key]; ok {
				continue
			}
			fc, err := findOrCreateFoodCategory(tx, m.FoodCategoryName)
			if err != nil {
				return err
			}
			foodCategoryIDByName[key] = fc.FoodCategoryID
		}

		for _, s := range p.Stores {
			pid, ok := profileIDByCode[s.OwnerCode]
			if !ok {
				return fmt.Errorf("owner code not found %s", s.OwnerCode)
			}
			storeProfileByStoreCode[s.Code] = pid

			storeImg := s.StoreImagePath
			if loc := strings.TrimSpace(s.StoreImageLocal); loc != "" {
				if minioClient == nil {
					return errors.New("minio client required for store_image_local")
				}
				key, err := uploadSeedImage(ctx, minioClient, absRoot, loc, constants.StoreImagePath, pid.String())
				if err != nil {
					return fmt.Errorf("store %s image: %w", s.Code, err)
				}
				storeImg = key
			}

			store := entity.Store{
				ProfileID:      pid,
				StoreType:      types.StoreType(s.StoreType),
				StoreStatus:    types.StoreStatus(s.StoreStatus),
				StoreImagePath: storeImg,
				StoreName:      s.StoreName,
				Address:        s.Address,
				Latitude:       s.Latitude,
				Longitude:      s.Longitude,
				PhoneNumber:    s.PhoneNumber,
				IsVerify:       s.IsVerify,
				BaseEntity:     database.BaseEntity{Active: true},
			}
			if err := tx.Create(&store).Error; err != nil {
				return err
			}
			storeIDByCode[s.Code] = store.StoreID

			for _, ot := range s.OpenTimes {
				open, _ := time.Parse(time.RFC3339, ot.OpenTime)
				closeT, _ := time.Parse(time.RFC3339, ot.CloseTime)
				normalizedDay, err := normalizeDayOfWeek(ot.DayOfWeek)
				if err != nil {
					return fmt.Errorf("store %s open_time day_of_week: %w", s.Code, err)
				}
				o := entity.OpenTime{
					StoreID:    store.StoreID,
					DayOfWeek:  normalizedDay,
					Open:       &open,
					Close:      &closeT,
					BaseEntity: database.BaseEntity{Active: true},
				}
				if err := tx.Create(&o).Error; err != nil {
					return err
				}
			}
			for _, cName := range s.StoreCategoryNames {
				cid := categoryIDByName[strings.ToLower(strings.TrimSpace(cName))]
				var exists int64
				if err := tx.Model(&entity.StoreCategoryAssignment{}).
					Where("store_id = ? AND store_category_id = ?", store.StoreID, cid).
					Count(&exists).Error; err != nil {
					return err
				}
				if exists > 0 {
					continue
				}
				assign := entity.StoreCategoryAssignment{
					StoreCategoryID: cid,
					StoreID:         store.StoreID,
					BaseEntity:      database.BaseEntity{Active: true},
				}
				if err := tx.Create(&assign).Error; err != nil {
					return err
				}
			}
		}

		for _, m := range p.Menus {
			sid := storeIDByCode[m.StoreCode]
			fcid := foodCategoryIDByName[strings.ToLower(strings.TrimSpace(m.FoodCategoryName))]
			ownerPID, ok := storeProfileByStoreCode[m.StoreCode]
			if !ok {
				return fmt.Errorf("menu %s unknown store %s", m.Code, m.StoreCode)
			}

			menuImg := m.ImagePath
			if loc := strings.TrimSpace(m.ImageLocal); loc != "" {
				if minioClient == nil {
					return errors.New("minio client required for image_local")
				}
				key, err := uploadSeedImage(ctx, minioClient, absRoot, loc, constants.MenuImagePath, ownerPID.String())
				if err != nil {
					return fmt.Errorf("menu %s image: %w", m.Code, err)
				}
				menuImg = key
			}

			desc := m.Description
			stock := m.Stock
			salePrice := m.Price - m.Discount
			menu := entity.Menu{
				StoreID:        sid,
				FoodCategoryID: fcid,
				ImagePath:      menuImg,
				Topic:          m.Topic,
				IsSale:         true, // consumer menu listing uses is_sale; seed menus should all be listed
				Name:           m.Name,
				Description:    &desc,
				Price:          m.Price,
				Discount:       m.Discount,
				SalePrice:      salePrice,
				Stock:          &stock,
				BaseEntity:     database.BaseEntity{Active: true},
			}
			if err := tx.Create(&menu).Error; err != nil {
				return err
			}
			menuIDByCode[m.Code] = menu.MenuID
			for _, a := range m.Attributes {
				attr := entity.Attribute{
					MenuID:        menu.MenuID,
					Topic:         a.Topic,
					IsRequired:    a.IsRequired,
					IsMultiple:    a.IsMultiple,
					SelectedCount: a.SelectedCount,
					BaseEntity:    database.BaseEntity{Active: true},
				}
				if err := tx.Create(&attr).Error; err != nil {
					return err
				}
				for _, v := range a.Values {
					av := entity.AttributeValue{
						AttributeID: attr.AttributeID,
						Topic:       v.Topic,
						Price:       v.Price,
						BaseEntity:  database.BaseEntity{Active: true},
					}
					if err := tx.Create(&av).Error; err != nil {
						return err
					}
				}
			}
		}

		for _, o := range p.Orders {
			pid := profileIDByCode[o.CustomerCode]
			sid := storeIDByCode[o.StoreCode]
			createdAt, _ := time.Parse(time.RFC3339, o.CreatedAt)
			completedAt, _ := time.Parse(time.RFC3339, o.CompletedAt)
			order := entity.Order{
				ProfileID:                   pid,
				StoreID:                     sid,
				OrderType:                   types.TransportType(o.OrderType),
				TotalPrice:                  0,
				Status:                      types.OrderStatusType(o.Status),
				CompletedAt:                 &completedAt,
				PaymentType:                 types.PaymentType(o.PaymentType),
				TransportPrice:              &o.TransportPrice,
				SnapshotStoreName:           "", // set after load store
				SnapshotStoreAddress:        "",
				SnapshotStorePhoneNumber:    "",
				SnapshotCustomerName:        o.SnapshotCustomerName,
				SnapshotCustomerPhoneNumber: o.SnapshotCustomerPhone,
				SnapshotCustomerAddress:     o.SnapshotCustomerAddress,
				SnapshotCustomerAddressName: o.SnapshotCustomerAddressName,
				SnapshotCustomerLatitude:    o.SnapshotCustomerLatitude,
				SnapshotCustomerLongitude:   o.SnapshotCustomerLongitude,
				BaseEntity:                  database.BaseEntity{Active: true},
			}
			var store entity.Store
			if err := tx.First(&store, sid).Error; err != nil {
				return err
			}
			order.SnapshotStoreName = store.StoreName
			order.SnapshotStoreAddress = store.Address
			order.SnapshotStorePhoneNumber = store.PhoneNumber
			order.CreatedAt = createdAt
			order.UpdatedAt = createdAt
			if err := tx.Create(&order).Error; err != nil {
				return err
			}
			orderIDByCode[o.Code] = order.OrderID

			var total float64
			for _, it := range o.Items {
				mid := menuIDByCode[it.MenuCode]
				var menu entity.Menu
				if err := tx.First(&menu, mid).Error; err != nil {
					return err
				}
				unitPrice := menu.Price
				total += unitPrice * float64(it.Quantity)
				oi := entity.OrderItem{
					OrderID:           order.OrderID,
					MenuID:            mid,
					Quantity:          it.Quantity,
					SnapshotMenuName:  menu.Name,
					SnapshotMenuPrice: menu.Price,
					PriceAtPurchase:   unitPrice,
					BaseEntity:        database.BaseEntity{Active: true},
				}
				if err := tx.Create(&oi).Error; err != nil {
					return err
				}
			}
			if err := tx.Model(&entity.Order{}).Where("order_id = ?", order.OrderID).Update("total_price", total).Error; err != nil {
				return err
			}
		}

		for _, r := range p.Reviews {
			if strings.ToLower(r.Target) != "store" {
				continue
			}
			orderID := orderIDByCode[r.OrderCode]
			if orderID == 0 {
				continue
			}
			var ord entity.Order
			if err := tx.First(&ord, orderID).Error; err != nil {
				return err
			}
			comment := r.Comment
			sr := entity.StoreReview{
				OrderID:           orderID,
				ReviewerProfileID: ord.ProfileID,
				StoreID:           ord.StoreID,
				Stars:             r.Rating,
				Comment:           &comment,
				BaseEntity:        database.BaseEntity{Active: true},
			}
			if t, err := time.Parse(time.RFC3339, r.CreatedAt); err == nil {
				sr.CreatedAt = t
				sr.UpdatedAt = t
			}
			if err := tx.Create(&sr).Error; err != nil {
				return err
			}
		}
		if err := syncStoreRatingAggregates(tx); err != nil {
			return fmt.Errorf("sync store rating aggregates: %w", err)
		}
		return nil
	})
}

// syncStoreRatingAggregates sets stores.rating and stores.review_count from store_reviews (same as CreateStoreReview usecase).
func syncStoreRatingAggregates(tx *gorm.DB) error {
	var rows []struct {
		StoreID int64   `gorm:"column:store_id"`
		Avg     float64 `gorm:"column:avg"`
		Cnt     int64   `gorm:"column:cnt"`
	}
	if err := tx.Model(&entity.StoreReview{}).
		Select("store_id, AVG(stars)::float8 AS avg, COUNT(*) AS cnt").
		Where("active = ?", true).
		Group("store_id").
		Scan(&rows).Error; err != nil {
		return err
	}
	for _, r := range rows {
		if err := tx.Model(&entity.Store{}).
			Where("store_id = ?", r.StoreID).
			Updates(map[string]interface{}{
				"rating":       r.Avg,
				"review_count": r.Cnt,
			}).Error; err != nil {
			return err
		}
	}
	return nil
}

func postValidate(db *gorm.DB, p *payload) error {
	var orderCount, itemCount int64
	if err := db.Model(&entity.Order{}).Count(&orderCount).Error; err != nil {
		return err
	}
	if err := db.Model(&entity.OrderItem{}).Count(&itemCount).Error; err != nil {
		return err
	}
	if orderCount < int64(len(p.Orders)) {
		return fmt.Errorf("orders inserted mismatch: got=%d expected>=%d", orderCount, len(p.Orders))
	}
	if itemCount == 0 {
		return errors.New("no order items inserted")
	}

	// basic total consistency check sampled
	var orders []entity.Order
	if err := db.Limit(50).Find(&orders).Error; err != nil {
		return err
	}
	for _, o := range orders {
		var items []entity.OrderItem
		if err := db.Where("order_id = ?", o.OrderID).Find(&items).Error; err != nil {
			return err
		}
		var total float64
		for _, it := range items {
			total += it.PriceAtPurchase * float64(it.Quantity)
		}
		if abs(total-o.TotalPrice) > 0.01 {
			return fmt.Errorf("order total mismatch order_id=%d expected=%.2f actual=%.2f", o.OrderID, total, o.TotalPrice)
		}
	}
	return nil
}

func abs(v float64) float64 {
	if v < 0 {
		return -v
	}
	return v
}

func findOrCreateStoreCategory(tx *gorm.DB, name string) (*entity.StoreCategory, error) {
	normalized := strings.TrimSpace(strings.ToLower(name))
	var cat entity.StoreCategory
	err := tx.Where("LOWER(category_name) = ?", normalized).First(&cat).Error
	if err == nil {
		return &cat, nil
	}
	if !errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, err
	}

	cat = entity.StoreCategory{
		CategoryName: name,
		BaseEntity:   database.BaseEntity{Active: true},
	}
	if err := tx.Create(&cat).Error; err == nil {
		return &cat, nil
	}

	// If another tx inserted concurrently, fetch again.
	if err := tx.Where("LOWER(category_name) = ?", normalized).First(&cat).Error; err != nil {
		return nil, err
	}
	return &cat, nil
}

func findOrCreateFoodCategory(tx *gorm.DB, name string) (*entity.FoodCategory, error) {
	normalized := strings.TrimSpace(strings.ToLower(name))
	var cat entity.FoodCategory
	err := tx.Where("LOWER(food_category_name) = ?", normalized).First(&cat).Error
	if err == nil {
		return &cat, nil
	}
	if !errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, err
	}

	cat = entity.FoodCategory{
		FoodCategoryName: name,
		BaseEntity:       database.BaseEntity{Active: true},
	}
	if err := tx.Create(&cat).Error; err == nil {
		return &cat, nil
	}

	// If another tx inserted concurrently, fetch again.
	if err := tx.Where("LOWER(food_category_name) = ?", normalized).First(&cat).Error; err != nil {
		return nil, err
	}
	return &cat, nil
}
