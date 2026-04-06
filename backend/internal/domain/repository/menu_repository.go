package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type MenuRepository interface {
	CreateMenu(ctx context.Context, menu *entity.Menu) (*entity.Menu, error)
	FindMenuByMenuID(ctx context.Context, menuID int64) (*entity.Menu, error)
	FindMenusByMenuIDs(ctx context.Context, menuIDs []int64) ([]*entity.Menu, error)
	FindMenuByMenuIDAndStoreID(ctx context.Context, menuID int64, storeID int64) (*entity.Menu, error)
	FindMenuByStoreID(ctx context.Context, storeID int64) ([]*entity.Menu, error)
	FindSaleMenuByStoreID(ctx context.Context, storeID int64) ([]*entity.Menu, error)
	UpdateMenu(ctx context.Context, menu *entity.Menu) error
	UpdateFields(ctx context.Context, menuID int64, data map[string]interface{}) error
	DeleteMenuByID(ctx context.Context, menuID int64) error
	SoftDelete(ctx context.Context, menuID int64) error
	UpdateStock(ctx context.Context, menuID int64, newStock int64) error
	UpdateTotalOrderedQuantity(ctx context.Context, menuID int64, quantity int64) error
	// Export/reporting
	ListActiveMenusWithCategory(ctx context.Context) ([]*entity.Menu, error)
}
