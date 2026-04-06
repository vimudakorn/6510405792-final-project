package database

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"gorm.io/gorm"
)

type ctxDBKey struct{}

func WithTx(ctx context.Context, tx *gorm.DB) context.Context {
	return context.WithValue(ctx, ctxDBKey{}, tx)
}

func GetDB(ctx context.Context, db *gorm.DB) *gorm.DB {
	if tx, ok := ctx.Value(ctxDBKey{}).(*gorm.DB); ok {
		return tx
	}
	return db
}

type GormTransactionManager struct {
	DB *gorm.DB
}

// NewGormTransactionManager creates a new GORM transaction manager
func NewGormTransactionManager(db *gorm.DB) service.TransactionService {
	return &GormTransactionManager{
		DB: db,
	}
}

func (t *GormTransactionManager) Do(ctx context.Context, fn func(ctx context.Context) error) error {
	return t.DB.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		ctxTx := WithTx(ctx, tx)
		return fn(ctxTx)
	})
}
