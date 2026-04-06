package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
)

type ProfileRepository interface {
	FindByEmail(ctx context.Context, email string) (*entity.Profile, error)
	FindByProfileID(ctx context.Context, profileID uuid.UUID) (*entity.Profile, error)
	Create(ctx context.Context, profile *entity.Profile) error
	Update(ctx context.Context, profile *entity.Profile) error
	ListActiveProfiles(ctx context.Context) ([]*entity.Profile, error)
	// FindProfileIDsWithExpiredBan returns profile IDs where banned_until < now, banned_until is not null, and ban_occurrence_index != 9.
	FindProfileIDsWithExpiredBan(ctx context.Context) ([]uuid.UUID, error)
}
