package repository

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type RiderDocumentRepositoryImpl struct {
	db *gorm.DB
}

func NewRiderDocumentRepositoryImpl(db *gorm.DB) repository.RiderDocumentRepository {
	return &RiderDocumentRepositoryImpl{db: db}
}

// Create implements repository.RiderDocumentRepository.
func (r *RiderDocumentRepositoryImpl) Create(ctx context.Context, doc *entity.RiderDocument) error {
	db := database.GetDB(ctx, r.db)
	doc.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(doc).Error
}

// ListByRiderID implements repository.RiderDocumentRepository.
func (r *RiderDocumentRepositoryImpl) ListByRiderID(ctx context.Context, riderID int64) ([]*entity.RiderDocument, error) {
	var docs []*entity.RiderDocument
	db := database.GetDB(ctx, r.db)
	err := db.WithContext(ctx).Where("rider_id = ?", riderID).Find(&docs).Error
	if err != nil {
		return nil, err
	}
	return docs, nil
}
