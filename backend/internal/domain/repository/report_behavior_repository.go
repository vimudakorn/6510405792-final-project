package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
)

type ReportBehaviorRepository interface {
	Create(ctx context.Context, reportBehavior *entity.ReportBehavior) error
	FindByOrderAndReporter(ctx context.Context, orderID int64, reporterID uuid.UUID) (*entity.ReportBehavior, error)
	FindReportBehaviorWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.ReportBehavior, int64, error)
}
