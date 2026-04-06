package usecase

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type ReportBehaviorUsecase interface {
	CreateReport(ctx context.Context, req *model.ReportBehaviorCreateRequest) error
	FindReportBehaviorPagination(ctx context.Context, req *model.FindReportBehaviorPaginationRequest) (*model.FindReportBehaviorPaginationResponse, error)
}
