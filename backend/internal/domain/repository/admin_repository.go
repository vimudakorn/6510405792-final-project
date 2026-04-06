package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
)

type AdminRepository interface {
	Create(ctx context.Context, admin *entity.Admin) error
	FindByProfileID(ctx context.Context, profileID uuid.UUID) (*entity.Admin, error)
	UpdateFields(ctx context.Context, adminID int64, data map[string]interface{}) error
	FindAllWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.Admin, int64, error)
	// FindAllProfileIDs returns profile_id of every non-soft-deleted admin (for broadcasting notifications).
	FindAllProfileIDs(ctx context.Context) ([]uuid.UUID, error)
}
