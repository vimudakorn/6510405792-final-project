package entity

import (
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
)

type OpenTime struct {
	database.BaseEntity
	OpenTimeID int64 `gorm:"primaryKey;autoIncrement"`
	StoreID    int64 `gorm:"uniqueIndex:idx_open_time"`
	DayOfWeek  int64 `gorm:"uniqueIndex:idx_open_time"` // 1 = Monday, ...

	Open  *time.Time
	Close *time.Time
}
