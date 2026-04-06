package repository

import (
	"context"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"gorm.io/gorm"
)

type OrderJobOfferRepositoryImpl struct {
	db *gorm.DB
}

func NewOrderJobOfferRepositoryImpl(db *gorm.DB) repository.OrderJobOfferRepository {
	return &OrderJobOfferRepositoryImpl{db: db}
}

func (o *OrderJobOfferRepositoryImpl) Create(ctx context.Context, offer *entity.OrderJobOffer) error {
	db := database.GetDB(ctx, o.db)
	offer.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(offer).Error
}

func (o *OrderJobOfferRepositoryImpl) DeleteByOrderID(ctx context.Context, orderID int64) error {
	db := database.GetDB(ctx, o.db)
	return db.WithContext(ctx).
		Unscoped().
		Where("order_id = ?", orderID).
		Delete(&entity.OrderJobOffer{}).Error
}

func (o *OrderJobOfferRepositoryImpl) FindPendingExpiredByOrderID(ctx context.Context, orderID int64, now time.Time) ([]*entity.OrderJobOffer, error) {
	offers := []*entity.OrderJobOffer{}
	db := database.GetDB(ctx, o.db)
	err := db.WithContext(ctx).
		Where("order_id = ?", orderID).
		Where("status = ?", entity.JobOfferStatusPending).
		Where("expires_at <= ?", now).
		Find(&offers).Error
	if err != nil {
		return nil, err
	}
	return offers, nil
}

func (o *OrderJobOfferRepositoryImpl) FindOfferedRiderIDsByOrderID(ctx context.Context, orderID int64) ([]int64, error) {
	var riderIDs []int64
	db := database.GetDB(ctx, o.db)
	err := db.WithContext(ctx).
		Model(&entity.OrderJobOffer{}).
		Where("order_id = ?", orderID).
		Pluck("rider_id", &riderIDs).Error
	if err != nil {
		return nil, err
	}
	return riderIDs, nil
}

func (o *OrderJobOfferRepositoryImpl) UpdateStatusToExpired(ctx context.Context, offerIDs []int64) error {
	if len(offerIDs) == 0 {
		return nil
	}
	db := database.GetDB(ctx, o.db)
	return db.WithContext(ctx).
		Model(&entity.OrderJobOffer{}).
		Where("order_job_offer_id IN ?", offerIDs).
		Update("status", entity.JobOfferStatusExpired).Error
}

func (o *OrderJobOfferRepositoryImpl) IsRiderOfferedForOrder(ctx context.Context, orderID int64, riderProfileID interface{}) (bool, error) {
	var count int64
	db := database.GetDB(ctx, o.db)
	err := db.WithContext(ctx).
		Model(&entity.OrderJobOffer{}).
		Joins("JOIN riders ON riders.rider_id = order_job_offers.rider_id").
		Where("order_job_offers.order_id = ?", orderID).
		Where("riders.profile_id = ?", riderProfileID).
		Count(&count).Error
	if err != nil {
		return false, err
	}
	return count > 0, nil
}

// HasValidPendingOfferForOrder returns true if this rider has a pending, non-expired offer for this order.
func (o *OrderJobOfferRepositoryImpl) HasValidPendingOfferForOrder(ctx context.Context, orderID int64, riderProfileID uuid.UUID, now time.Time) (bool, error) {
	var count int64
	db := database.GetDB(ctx, o.db)
	err := db.WithContext(ctx).
		Model(&entity.OrderJobOffer{}).
		Joins("JOIN riders ON riders.rider_id = order_job_offers.rider_id").
		Where("order_job_offers.order_id = ?", orderID).
		Where("riders.profile_id = ?", riderProfileID).
		Where("order_job_offers.status = ?", entity.JobOfferStatusPending).
		Where("order_job_offers.expires_at > ?", now).
		Count(&count).Error
	if err != nil {
		return false, err
	}
	return count > 0, nil
}

// DeletePendingByRiderProfileID deletes all pending, non-expired job offers for a given rider (by profileID)
// across all orders. This is used when the rider accepts one job so that other offers can be re-sent to them
// in future rounds if they become ready again.
func (o *OrderJobOfferRepositoryImpl) DeletePendingByRiderProfileID(ctx context.Context, riderProfileID uuid.UUID, now time.Time) error {
	db := database.GetDB(ctx, o.db)
	// Use subquery on rider_id instead of DELETE ... JOIN to avoid SQL errors on Postgres.
	sub := db.WithContext(ctx).
		Model(&entity.Rider{}).
		Where("profile_id = ?", riderProfileID).
		Select("rider_id")

	return db.WithContext(ctx).
		Unscoped().
		Where("rider_id IN (?)", sub).
		Where("status = ?", entity.JobOfferStatusPending).
		Where("expires_at > ?", now).
		Delete(&entity.OrderJobOffer{}).Error
}

// FindPendingOrderIDsByRiderProfileID returns distinct order IDs that have pending, non-expired offers for this rider.
func (o *OrderJobOfferRepositoryImpl) FindPendingOrderIDsByRiderProfileID(ctx context.Context, riderProfileID uuid.UUID, now time.Time) ([]int64, error) {
	sub := o.db.WithContext(ctx).
		Model(&entity.Rider{}).
		Where("profile_id = ?", riderProfileID).
		Select("rider_id")

	var orderIDs []int64
	err := o.db.WithContext(ctx).
		Model(&entity.OrderJobOffer{}).
		Where("rider_id IN (?)", sub).
		Where("status = ?", entity.JobOfferStatusPending).
		Where("expires_at > ?", now).
		Distinct("order_id").
		Pluck("order_id", &orderIDs).Error
	if err != nil {
		return nil, err
	}
	return orderIDs, nil
}

// FindPendingOfferIDsByRiderProfileID returns order_job_offer_id for all pending, non-expired offers for this rider.
func (o *OrderJobOfferRepositoryImpl) FindPendingOfferIDsByRiderProfileID(ctx context.Context, riderProfileID uuid.UUID, now time.Time) ([]int64, error) {
	sub := o.db.WithContext(ctx).
		Model(&entity.Rider{}).
		Where("profile_id = ?", riderProfileID).
		Select("rider_id")

	var offerIDs []int64
	err := o.db.WithContext(ctx).
		Model(&entity.OrderJobOffer{}).
		Where("rider_id IN (?)", sub).
		Where("status = ?", entity.JobOfferStatusPending).
		Where("expires_at > ?", now).
		Pluck("order_job_offer_id", &offerIDs).Error
	if err != nil {
		return nil, err
	}
	return offerIDs, nil
}
