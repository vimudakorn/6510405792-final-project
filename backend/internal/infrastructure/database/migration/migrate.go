package migration

import (
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"gorm.io/gorm"
)

// MigrateAll runs migrations for the provided models
// This function accepts models as parameters to avoid import cycle
// Call it from main.go or initialization code that can import both database and entity packages
func MigrateAll(db *gorm.DB, models ...interface{}) error {
	return db.AutoMigrate(models...)
}

// MigrateAllEntities runs all migrations in a single AutoMigrate call
// Note: GORM AutoMigrate processes models sequentially and creates foreign key constraints immediately.
// When Profile is processed, it may try to create FK constraints to Store, Rider, Admin, FavouriteStore
// tables that don't exist yet, even though Profile has gorm:"-" tags for those relationships.
//
// Solution: Migrate in dependency order OR use DisableForeignKeyConstraintWhenMigrating in GORM Config.
// For now, we migrate all together - if errors occur, the tables need to be created in order.
func MigrateAllEntities(db *gorm.DB) error {
	// All entities are passed to AutoMigrate in one call
	// GORM will process them sequentially, but may fail if FK constraints reference non-existent tables
	return db.AutoMigrate(
		&entity.Profile{},
		&entity.User{},
		&entity.Address{},
		&entity.Store{},
		&entity.Rider{},
		&entity.RiderDocument{},
		&entity.Admin{},
		&entity.StoreCategory{},
		&entity.StoreCategoryAssignment{},
		&entity.OpenTime{},
		&entity.Menu{},
		&entity.Attribute{},
		&entity.AttributeValue{},
		&entity.FavouriteStore{},
		&entity.Order{},
		&entity.OrderItem{},
		&entity.OrderJobOffer{},
		&entity.StoreReview{},
		&entity.RiderReview{},
		&entity.ReportBehavior{},
		&entity.BehaviorScoreEvent{},
		&entity.FoodCategory{},
		&entity.Cart{},
		&entity.CartItem{},
		&entity.Notification{},
	)
}
