package usecase

import (
	"context"
	"log/slog"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/config"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type DefaultSystemUsecaseImpl struct {
	argonService      service.ArgonService
	defaultSystemCfg  config.DefaultSystemConfig
	userRepo          repository.UserRepository
	profileRepo       repository.ProfileRepository
	adminRepo         repository.AdminRepository
	storeCategoryRepo repository.StoreCategoryRepository
}

func NewDefaultSystemUsecaseImpl(argonService service.ArgonService, defaultSystemCfg config.DefaultSystemConfig, userRepo repository.UserRepository, profileRepo repository.ProfileRepository, adminRepo repository.AdminRepository, storeCategoryRepo repository.StoreCategoryRepository) usecase.DefaultSystemUsecase {
	return &DefaultSystemUsecaseImpl{
		argonService:      argonService,
		defaultSystemCfg:  defaultSystemCfg,
		userRepo:          userRepo,
		profileRepo:       profileRepo,
		adminRepo:         adminRepo,
		storeCategoryRepo: storeCategoryRepo,
	}
}

func (uc *DefaultSystemUsecaseImpl) SetDefaultSystem(ctx context.Context) error {
	userCount, err := uc.userRepo.Count()
	if err != nil {
		slog.Error("Error at count query")
		return nil
	}

	if userCount < 1 {
		// Create Admin user
		if err := uc.createDefaultAdminUser(ctx); err != nil {
			slog.Error("Failed to create default admin user", "error", err)
			return err
		}
	} else {
		slog.Info("This system already has users")
	}

	if err := uc.ensureDefaultAdminProfileFields(ctx); err != nil {
		slog.Error("Failed to ensure default admin profile fields", "error", err)
		return err
	}

	if err := uc.ensureDefaultStoreCategories(ctx); err != nil {
		slog.Error("Failed to ensure default store categories", "error", err)
		return err
	}

	return nil
}

func (uc *DefaultSystemUsecaseImpl) createDefaultAdminUser(ctx context.Context) error {
	slog.Info("Creating default admin user...")

	hashedPassword, err := uc.argonService.HashPassword(uc.defaultSystemCfg.AdminPassword)
	if err != nil {
		slog.Error("Failed to hash password", "error", err)
		return err
	}

	newProfileID := uuid.New()
	defaultDOB := time.Date(1990, time.January, 1, 0, 0, 0, 0, time.UTC)
	defaultGender := types.GenderTypeMale

	profile := &entity.Profile{
		ProfileID:   newProfileID,
		Email:       uc.defaultSystemCfg.AdminUsername,
		FirstName:   "วิมุดากร",
		LastName:    "กิจเตชะพานิช",
		DOB:         &defaultDOB,
		Gender:      &defaultGender,
		PhoneNumber: "0666666666",
	}

	if err := uc.profileRepo.Create(ctx, profile); err != nil {
		slog.Error("Failed to create default admin profile", "error", err)
		return err
	}

	admin := &entity.Admin{
		ProfileID: newProfileID,
		FirstName: "ผู้ดูแล",
		LastName:  "ระบบ",
	}

	if err := uc.adminRepo.Create(ctx, admin); err != nil {
		slog.Error("Failed to create default admin", "error", err)
		return err
	}

	user := &entity.User{
		ProfileID:    &newProfileID,
		Email:        &uc.defaultSystemCfg.AdminUsername,
		PasswordHash: &hashedPassword,
	}

	if err := uc.userRepo.CreateUser(ctx, user); err != nil {
		slog.Error("Failed to create default admin user", "error", err)
		return err
	}

	return nil
}

func (uc *DefaultSystemUsecaseImpl) ensureDefaultAdminProfileFields(ctx context.Context) error {
	profile, err := uc.profileRepo.FindByEmail(ctx, uc.defaultSystemCfg.AdminUsername)
	if err != nil || profile == nil {
		return err
	}

	needsUpdate := false
	if profile.DOB == nil {
		defaultDOB := time.Date(1990, time.January, 1, 0, 0, 0, 0, time.UTC)
		profile.DOB = &defaultDOB
		needsUpdate = true
	}
	if profile.Gender == nil {
		defaultGender := types.GenderTypeMale
		profile.Gender = &defaultGender
		needsUpdate = true
	}

	if !needsUpdate {
		return nil
	}

	return uc.profileRepo.Update(ctx, profile)
}

func (uc *DefaultSystemUsecaseImpl) ensureDefaultStoreCategories(ctx context.Context) error {
	existing, err := uc.storeCategoryRepo.FindAll(ctx)
	if err != nil {
		return err
	}

	byName := make(map[string]struct{}, len(existing))
	for _, c := range existing {
		byName[strings.ToLower(strings.TrimSpace(c.CategoryName))] = struct{}{}
	}

	defaultNames := []string{
		"สตรีทฟู้ด/รถเข็น",
		"ชานมไข่มุก",
		"อาหารญี่ปุ่น",
		"อาหารอีสาน",
		"อาหารไทย",
		"อาหารทะเล",
		"อาหารเช้า",
		"ก๋วยเตี๋ยว",
		"ของหวาน",
		"ร้านกาแฟ",
		"เบเกอรี่/เค้ก",
		"อาหารตามสั่ง",
		"อาหารจีน",
		"อาหารจานเดียว",
		"ข้าวต้ม",
		"ฟาสต์ฟู้ด",
		"อาหารเวียดนาม",
		"ซูชิ",
		"อาหารคลีน/สลัด",
		"ติ่มซำ",
		"อื่นๆ",
	}

	for _, name := range defaultNames {
		key := strings.ToLower(strings.TrimSpace(name))
		if _, ok := byName[key]; ok {
			continue
		}
		c := &entity.StoreCategory{CategoryName: name}
		if err := uc.storeCategoryRepo.CreateStoreCategory(ctx, c); err != nil {
			return err
		}
	}
	return nil
}
