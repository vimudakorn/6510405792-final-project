package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
)

type RiderRepository interface {
	FindByProfileID(ctx context.Context, profileID uuid.UUID) (*entity.Rider, error)
	FindByID(ctx context.Context, riderID int64) (*entity.Rider, error)
	FindRidersByProfileIDs(ctx context.Context, profileIDs []uuid.UUID) ([]*entity.Rider, error)
	Create(ctx context.Context, rider *entity.Rider) error
	AdminUpdateVerifyStatus(ctx context.Context, riderID int64, isVerify bool) error
	UpdateFields(ctx context.Context, riderID int64, data map[string]interface{}) error
	// FindRiderIDsWithExpiredBan returns rider IDs where banned_until < now, banned_until is not null, and ban_occurrence_index != 9.
	FindRiderIDsWithExpiredBan(ctx context.Context) ([]int64, error)
	FindAllWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.Rider, int64, error)
}
