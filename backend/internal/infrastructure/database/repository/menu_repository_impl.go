package repository

import (
	"context"
	"errors"
	"log/slog"
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type MenuRepositoryImpl struct {
	db *gorm.DB
}

func NewMenuRepositoryImpl(db *gorm.DB) repository.MenuRepository {
	return &MenuRepositoryImpl{db: db}
}

// CreateMenuFromProfileID implements repository.MenuRepository.
func (m *MenuRepositoryImpl) CreateMenu(ctx context.Context, menu *entity.Menu) (*entity.Menu, error) {
	db := database.GetDB(ctx, m.db)
	menu.SetAuditFields(ctx)
	err := db.WithContext(ctx).Create(menu).Error
	if err != nil {
		return nil, err
	}
	return menu, nil
}

// FindMenuByMenuID implements repository.MenuRepository.
func (m *MenuRepositoryImpl) FindMenuByMenuID(ctx context.Context, menuID int64) (*entity.Menu, error) {
	menu := &entity.Menu{}
	db := database.GetDB(ctx, m.db)
	err := db.WithContext(ctx).
		Preload("FoodCategory").
		Preload("Attributes", func(db *gorm.DB) *gorm.DB {
			return db.Preload("AttributeValues")
		}).
		Where("menu_id = ?", menuID).
		First(menu).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, err
		}
		return nil, err
	}
	return menu, nil
}

// FindMenusByMenuIDs implements repository.MenuRepository.
func (m *MenuRepositoryImpl) FindMenusByMenuIDs(ctx context.Context, menuIDs []int64) ([]*entity.Menu, error) {
	if len(menuIDs) == 0 {
		return []*entity.Menu{}, nil
	}
	menus := []*entity.Menu{}
	db := database.GetDB(ctx, m.db)
	err := db.WithContext(ctx).
		Preload("FoodCategory").
		Preload("Attributes", func(db *gorm.DB) *gorm.DB {
			return db.Preload("AttributeValues")
		}).
		Where("menu_id IN ?", menuIDs).
		Find(&menus).Error
	if err != nil {
		return nil, err
	}
	return menus, nil
}

// FindMenuByMenuID implements repository.MenuRepository.
func (m *MenuRepositoryImpl) FindMenuByMenuIDAndStoreID(ctx context.Context, menuID int64, storeID int64) (*entity.Menu, error) {
	menu := &entity.Menu{}
	db := database.GetDB(ctx, m.db)
	err := db.WithContext(ctx).
		Preload("FoodCategory").
		Preload("Attributes", func(db *gorm.DB) *gorm.DB {
			return db.Preload("AttributeValues")
		}).
		Where("menu_id = ? AND store_id = ?", menuID, storeID).
		First(menu).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil, err
		}
		return nil, err
	}
	return menu, nil
}

// FindMenuByStoreID implements repository.MenuRepository.
func (m *MenuRepositoryImpl) FindMenuByStoreID(ctx context.Context, storeID int64) ([]*entity.Menu, error) {
	menus := []*entity.Menu{}
	db := database.GetDB(ctx, m.db)
	err := db.WithContext(ctx).
		Preload("FoodCategory").
		Preload("Attributes", func(db *gorm.DB) *gorm.DB {
			return db.Preload("AttributeValues")
		}).
		Where("store_id = ?", storeID).
		Find(&menus).Error
	if err != nil {
		slog.Error("Database error in FindMenuByStoreID",
			"storeID", storeID,
			"error", err.Error(),
		)
		return nil, err
	}
	return menus, nil
}

func (m *MenuRepositoryImpl) FindSaleMenuByStoreID(ctx context.Context, storeID int64) ([]*entity.Menu, error) {
	menus := []*entity.Menu{}
	db := database.GetDB(ctx, m.db)
	err := db.WithContext(ctx).
		Preload("FoodCategory").
		Preload("Attributes", func(db *gorm.DB) *gorm.DB {
			return db.Preload("AttributeValues")
		}).
		Where("store_id = ? AND is_sale = ?", storeID, true).
		Find(&menus).Error
	if err != nil {
		slog.Error("Database error in FindSaleMenuByStoreID",
			"storeID", storeID,
			"error", err.Error(),
		)
		return nil, err
	}
	return menus, nil
}

func (m *MenuRepositoryImpl) ListActiveMenusWithCategory(ctx context.Context) ([]*entity.Menu, error) {
	menus := []*entity.Menu{}
	db := database.GetDB(ctx, m.db)
	err := db.WithContext(ctx).
		Preload("FoodCategory").
		Model(&entity.Menu{}).
		Where("menus.active = ?", true).
		Find(&menus).Error
	if err != nil {
		return nil, err
	}
	return menus, nil
}

// Update implements repository.MenuRepository.
func (m *MenuRepositoryImpl) UpdateMenu(ctx context.Context, menu *entity.Menu) error {
	db := database.GetDB(ctx, m.db)

	existing := &entity.Menu{}
	if err := db.WithContext(ctx).Where("menu_id = ?", menu.MenuID).First(existing).Error; err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil
		}
		return err
	}

	// Update only the fields that are provided
	existing.Topic = menu.Topic
	existing.IsSale = menu.IsSale
	existing.Name = menu.Name
	existing.Description = menu.Description
	existing.Price = menu.Price
	existing.Discount = menu.Discount
	existing.SalePrice = menu.SalePrice
	existing.Stock = menu.Stock
	existing.StartDiscount = menu.StartDiscount
	existing.EndDiscount = menu.EndDiscount
	existing.SetUpdatedBy(ctx)

	// Use Save with WHERE clause for optimistic locking using version
	result := db.WithContext(ctx).Model(existing).
		Where("menu_id = ? AND version = ?", existing.MenuID, existing.Version).
		Save(existing)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}
	return nil
}

// Update implements repository.StoreRepository.
func (m MenuRepositoryImpl) UpdateFields(ctx context.Context, menuID int64, data map[string]interface{}) error {
	db := database.GetDB(ctx, m.db)
	// Ensure map is not nil
	if data == nil {
		data = make(map[string]interface{})
	}

	temp := entity.Menu{}
	temp.SetUpdatedBy(ctx)
	if temp.UpdatedBy != nil {
		data["updated_by"] = temp.UpdatedBy
	}
	return db.WithContext(ctx).Model(&entity.Menu{MenuID: menuID}).Updates(data).Error
}

// DeleteMenu implements repository.MenuRepository.
func (m *MenuRepositoryImpl) DeleteMenuByID(ctx context.Context, menuID int64) error {
	db := database.GetDB(ctx, m.db)
	// Q: should i change to updates active = false instead?
	return db.WithContext(ctx).Where("menu_id = ?", menuID).Delete(&entity.Menu{}).Error
	// return db.WithContext(ctx).Model(&entity.Menu{}).Where("menu_id = ?", menuID).Update("active", false).Error
}

// Delete implements repository.StoreRepository.
func (s MenuRepositoryImpl) SoftDelete(ctx context.Context, menuID int64) error {
	db := database.GetDB(ctx, s.db)

	updateData := map[string]interface{}{
		"deleted_at": time.Now(),
	}

	// Set deleted_by from context if available
	store := entity.Menu{}
	store.SetDeletedBy(ctx)
	if store.DeletedBy != nil {
		updateData["deleted_by"] = store.DeletedBy
	}

	return db.WithContext(ctx).Model(&entity.Menu{MenuID: menuID}).
		Where("menu_id = ? AND deleted_at IS NULL", menuID).
		Updates(updateData).Error
}

// UpdateStock implements repository.MenuRepository.
func (m *MenuRepositoryImpl) UpdateStock(ctx context.Context, menuID int64, newStock int64) error {
	db := database.GetDB(ctx, m.db)
	existing := &entity.Menu{}
	if err := db.WithContext(ctx).Where("menu_id = ?", menuID).First(existing).Error; err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil
		}
		return err
	}

	// Update only the fields that are provided
	existing.Stock = &newStock
	existing.SetUpdatedBy(ctx)

	// Q: need to update version right
	result := db.WithContext(ctx).Model(existing).
		Where("menu_id = ? AND version = ?", existing.MenuID, existing.Version).
		Save(existing)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}
	return nil
}

// UpdateTotalOrderedQuantity implements repository.MenuRepository.
func (m *MenuRepositoryImpl) UpdateTotalOrderedQuantity(ctx context.Context, menuID int64, quantity int64) error {
	db := database.GetDB(ctx, m.db)
	existing := &entity.Menu{}
	if err := db.WithContext(ctx).Where("menu_id = ?", menuID).First(existing).Error; err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return nil
		}
		return err
	}

	// Update only the fields that are provided
	existing.TotalOrderedQuantity += quantity
	existing.SetUpdatedBy(ctx)

	// Q: need to update version right
	result := db.WithContext(ctx).Model(existing).
		Where("menu_id = ? AND version = ?", existing.MenuID, existing.Version).
		Save(existing)

	if result.Error != nil {
		return result.Error
	}

	if result.RowsAffected == 0 {
		return gorm.ErrRecordNotFound // Version mismatch or record not found
	}
	return nil
}
