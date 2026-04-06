package database

import (
	"context"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"gorm.io/gorm"
)

type BaseEntity struct {
	Active    bool      `gorm:"default:true"`
	Version   int64     `gorm:"default:1"`
	CreatedAt time.Time `gorm:"autoCreateTime"`
	CreatedBy *string
	UpdatedAt time.Time `gorm:"autoUpdateTime"`
	UpdatedBy *string
	DeletedAt gorm.DeletedAt `gorm:"index"`
	DeletedBy *string
}

// BeforeCreate hook to set timestamps and created_by
func (b *BaseEntity) BeforeCreate(tx *gorm.DB) error {
	now := time.Now()
	b.CreatedAt = now
	b.UpdatedAt = now
	return nil
}

// BeforeUpdate hook to set update timestamp and updated_by
func (b *BaseEntity) BeforeUpdate(tx *gorm.DB) error {
	b.UpdatedAt = time.Now()
	b.Version++
	return nil
}

// BeforeDelete hook to set deleted_by and active = false before soft delete
func (b *BaseEntity) BeforeDelete(tx *gorm.DB) error {
	// Set deleted_by from context if available
	if ctx := tx.Statement.Context; ctx != nil {
		if profileID := getProfileIDFromContext(ctx); profileID != "" {
			b.DeletedBy = &profileID
		}
	}
	return nil
}

// SetCreatedBy sets the created_by field from context
func (b *BaseEntity) SetCreatedBy(ctx context.Context) {
	if profileID := getProfileIDFromContext(ctx); profileID != "" {
		b.CreatedBy = &profileID
	}
}

// SetUpdatedBy sets the updated_by field from context
func (b *BaseEntity) SetUpdatedBy(ctx context.Context) {
	if profileID := getProfileIDFromContext(ctx); profileID != "" {
		b.UpdatedBy = &profileID
	}
}

// SetDeletedBy sets the deleted_by field from context
func (b *BaseEntity) SetDeletedBy(ctx context.Context) {
	if profileID := getProfileIDFromContext(ctx); profileID != "" {
		b.DeletedBy = &profileID
	}
}

// SetAuditFields sets all audit fields (created_by, updated_by) from context
func (b *BaseEntity) SetAuditFields(ctx context.Context) {
	b.SetCreatedBy(ctx)
	b.SetUpdatedBy(ctx)
}

// getProfileIDFromContext extracts profile ID from context
func getProfileIDFromContext(ctx context.Context) string {
	// Try to get ProfileID from context UserValue (set by middleware)
	if userValue := ctx.Value(constants.ProfileIDLocalKey); userValue != nil {
		if profileID, ok := userValue.(string); ok {
			return profileID
		}
		if profileID, ok := userValue.(uuid.UUID); ok {
			return profileID.String()
		}
	}

	return ""
}
