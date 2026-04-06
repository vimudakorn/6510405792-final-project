package service

import "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"

// ParquetExportService is responsible only for Parquet serialization (no DB access).
type ParquetExportService interface {
	OrdersToParquet(rows []model.OrderExportRow) ([]byte, error)
	OrderItemsToParquet(rows []model.OrderItemExportRow) ([]byte, error)
	UsersToParquet(rows []model.UserExportRow) ([]byte, error)
	MenusToParquet(rows []model.MenuExportRow) ([]byte, error)
	StoresToParquet(rows []model.StoreExportRow) ([]byte, error)
}

