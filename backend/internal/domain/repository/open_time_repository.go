package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type OpenTimeRepository interface {
	CreateOpenTime(ctx context.Context, openTime *entity.OpenTime) error
	UpdateOpenTime(ctx context.Context, openTime *entity.OpenTime) error
	FindByDayOfWeekAndStoreID(ctx context.Context, dayOfWeek int64, storeID int64) (*entity.OpenTime, error)
	UpsertOpenTime(ctx context.Context, openTime *entity.OpenTime) error
}
