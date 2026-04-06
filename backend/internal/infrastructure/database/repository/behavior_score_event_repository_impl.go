package repository

import (
	"context"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	domainrepo "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
	"gorm.io/gorm"
)

const behaviorScoreEventsTable = "behavior_score_events"

var behaviorScoreEventQueryFieldWhitelist = map[string]struct{}{
	"behavior_score_event_id": {},
	"event_code":              {},
	"order_id":                {},
	"target_rider_id":         {},
	"target_store_id":         {},
	"target_profile_id":       {},
	"score_delta":             {},
	"comment":                 {},
	"created_at":              {},
	"updated_at":              {},
}

var behaviorScoreEventSortColumnWhitelist = map[string]string{
	"behavior_score_event_id": behaviorScoreEventsTable + ".behavior_score_event_id",
	"event_code":              behaviorScoreEventsTable + ".event_code",
	"order_id":                behaviorScoreEventsTable + ".order_id",
	"score_delta":             behaviorScoreEventsTable + ".score_delta",
	"created_at":              behaviorScoreEventsTable + ".created_at",
	"updated_at":              behaviorScoreEventsTable + ".updated_at",
}

type BehaviorScoreEventRepositoryImpl struct {
	db *gorm.DB
}

func NewBehaviorScoreEventRepositoryImpl(db *gorm.DB) domainrepo.BehaviorScoreEventRepository {
	return &BehaviorScoreEventRepositoryImpl{db: db}
}

func (r *BehaviorScoreEventRepositoryImpl) Create(ctx context.Context, event *entity.BehaviorScoreEvent) error {
	db := database.GetDB(ctx, r.db)
	event.SetAuditFields(ctx)
	return db.WithContext(ctx).Create(event).Error
}

// FindByOrderID implements domainrepo.BehaviorScoreEventRepository.
func (r *BehaviorScoreEventRepositoryImpl) FindByOrderID(ctx context.Context, orderID int64) ([]*entity.BehaviorScoreEvent, error) {
	var events []*entity.BehaviorScoreEvent
	db := database.GetDB(ctx, r.db)
	err := db.WithContext(ctx).Where("order_id = ?", orderID).Order("behavior_score_event_id ASC").Find(&events).Error
	return events, err
}

func (r *BehaviorScoreEventRepositoryImpl) ExistsByOrderIDAndCode(ctx context.Context, orderID int64, eventCode string) (bool, error) {
	db := database.GetDB(ctx, r.db)
	var count int64
	if err := db.WithContext(ctx).
		Model(&entity.BehaviorScoreEvent{}).
		Where("order_id = ?", orderID).
		Where("event_code = ?", eventCode).
		Where("active = ?", true).
		Count(&count).Error; err != nil {
		return false, err
	}
	return count > 0, nil
}

func validateBehaviorScoreEventQueryGroups(groups []utils.QueryGroup) error {
	for _, g := range groups {
		for _, c := range g.Conditions {
			if _, ok := behaviorScoreEventQueryFieldWhitelist[c.Field]; !ok {
				return fmt.Errorf("%w: %s", domainrepo.ErrInvalidBehaviorScoreEventQueryField, c.Field)
			}
		}
	}
	return nil
}

// FindDeductionEventsWithOffsetPagination implements domainrepo.BehaviorScoreEventRepository.
func (r *BehaviorScoreEventRepositoryImpl) FindDeductionEventsWithOffsetPagination(ctx context.Context, options *offset_pagination.PageOptionsDto) ([]*entity.BehaviorScoreEvent, int64, error) {
	var events []*entity.BehaviorScoreEvent
	var totalCount int64
	db := database.GetDB(ctx, r.db)
	query := db.WithContext(ctx).Model(&entity.BehaviorScoreEvent{}).
		// Where(behaviorScoreEventsTable+".score_delta < ?", 0).
		Where(behaviorScoreEventsTable+".active = ?", true)

	if options.HasQuery() {
		parser := utils.NewQueryParser()
		groups, err := parser.ParseQuery(*options.GetQuery())
		if err != nil {
			return nil, 0, fmt.Errorf("%w: %v", domainrepo.ErrInvalidBehaviorScoreEventQuerySyntax, err)
		}
		if err := validateBehaviorScoreEventQueryGroups(groups); err != nil {
			return nil, 0, err
		}
		if len(groups) > 0 {
			whereClause, args := parser.BuildGORMWhere(groups)
			if whereClause != "" {
				query = query.Where(whereClause, args...)
			}
		}
	}

	if err := query.Count(&totalCount).Error; err != nil {
		return nil, 0, err
	}

	if options.IsSort() {
		sortBy := *options.GetSortBy()
		sortType := options.GetSortType().String()
		if col, ok := behaviorScoreEventSortColumnWhitelist[sortBy]; ok {
			query = query.Order(col + " " + sortType)
		} else {
			query = query.Order(behaviorScoreEventsTable + ".created_at DESC")
		}
	} else {
		query = query.Order(behaviorScoreEventsTable + ".created_at DESC")
	}

	offset := options.GetOffset()
	limit := options.GetSize()
	if err := query.Offset(offset).Limit(limit).Find(&events).Error; err != nil {
		return nil, 0, err
	}
	return events, totalCount, nil
}

func (r *BehaviorScoreEventRepositoryImpl) AddBehaviorScoreDelta(ctx context.Context, targetRole types.RoleType, riderID *int64, storeID *int64, profileID *uuid.UUID, delta int64) (newScore int64, err error) {
	db := database.GetDB(ctx, r.db)
	switch targetRole {
	case types.RoleTypeRider:
		if riderID == nil {
			return 0, errors.New("rider_id required for target_role rider")
		}
		if err := db.WithContext(ctx).Model(&entity.Rider{}).
			Where("rider_id = ?", *riderID).
			Update("behavior_score", gorm.Expr("LEAST(100, behavior_score + ?)", delta)).Error; err != nil {
			return 0, err
		}
		var rider entity.Rider
		if err := db.WithContext(ctx).Select("behavior_score").Where("rider_id = ?", *riderID).First(&rider).Error; err != nil {
			return 0, err
		}
		return rider.BehaviorScore, nil
	case types.RoleTypeStore:
		if storeID == nil {
			return 0, errors.New("store_id required for target_role store")
		}
		if err := db.WithContext(ctx).Model(&entity.Store{}).
			Where("store_id = ?", *storeID).
			Update("behavior_score", gorm.Expr("LEAST(100, behavior_score + ?)", delta)).Error; err != nil {
			return 0, err
		}
		var store entity.Store
		if err := db.WithContext(ctx).Select("behavior_score").Where("store_id = ?", *storeID).First(&store).Error; err != nil {
			return 0, err
		}
		return store.BehaviorScore, nil
	case types.RoleTypeUser:
		if profileID == nil {
			return 0, errors.New("profile_id required for target_role user")
		}
		if err := db.WithContext(ctx).Model(&entity.Profile{}).
			Where("profile_id = ?", *profileID).
			Update("behavior_score", gorm.Expr("LEAST(100, behavior_score + ?)", delta)).Error; err != nil {
			return 0, err
		}
		var profile entity.Profile
		if err := db.WithContext(ctx).Select("behavior_score").Where("profile_id = ?", *profileID).First(&profile).Error; err != nil {
			return 0, err
		}
		return profile.BehaviorScore, nil
	default:
		return 0, errors.New("invalid target_role for behavior score delta")
	}
}
