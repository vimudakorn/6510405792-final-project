package usecase

import (
	"context"
	"errors"
	"log/slog"
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type BehaviorScoreUsecaseImpl struct {
	behaviorScoreEventRepo repository.BehaviorScoreEventRepository
	profileRepo            repository.ProfileRepository
	riderRepo              repository.RiderRepository
	storeRepo              repository.StoreRepository
	txManager              service.TransactionService
}

func NewBehaviorScoreUsecaseImpl(
	behaviorScoreEventRepo repository.BehaviorScoreEventRepository,
	profileRepo repository.ProfileRepository,
	riderRepo repository.RiderRepository,
	storeRepo repository.StoreRepository,
	txManager service.TransactionService,
) usecase.BehaviorScoreUsecase {
	return &BehaviorScoreUsecaseImpl{
		behaviorScoreEventRepo: behaviorScoreEventRepo,
		profileRepo:            profileRepo,
		riderRepo:              riderRepo,
		storeRepo:              storeRepo,
		txManager:              txManager,
	}
}

func (b *BehaviorScoreUsecaseImpl) RecordEvent(ctx context.Context, input *usecase.RecordBehaviorScoreInput) error {
	if input == nil {
		return errors.New("input is required")
	}
	config := types.GetBehaviorEventConfig(input.EventCode)
	if config == nil {
		return errors.New("invalid or unknown event_code")
	}
	switch config.TargetRole {
	case types.RoleTypeRider:
		if input.TargetRiderID == nil {
			return errors.New("target_rider_id required for rider event")
		}
		if input.TargetStoreID != nil || input.TargetProfileID != nil {
			return errors.New("exactly one target must be set")
		}
	case types.RoleTypeStore:
		if input.TargetStoreID == nil {
			return errors.New("target_store_id required for store event")
		}
		if input.TargetRiderID != nil || input.TargetProfileID != nil {
			return errors.New("exactly one target must be set")
		}
	case types.RoleTypeUser:
		if input.TargetProfileID == nil {
			return errors.New("target_profile_id required for user event")
		}
		if input.TargetRiderID != nil || input.TargetStoreID != nil {
			return errors.New("exactly one target must be set")
		}
	}

	event := &entity.BehaviorScoreEvent{
		EventCode:       input.EventCode,
		OrderID:         input.OrderID,
		TargetRiderID:   input.TargetRiderID,
		TargetStoreID:   input.TargetStoreID,
		TargetProfileID: input.TargetProfileID,
		ScoreDelta:      config.ScoreDelta,
		Comment:         input.Comment,
	}

	return b.txManager.Do(ctx, func(ctx context.Context) error {
		if err := b.behaviorScoreEventRepo.Create(ctx, event); err != nil {
			return err
		}
		newScore, err := b.behaviorScoreEventRepo.AddBehaviorScoreDelta(ctx, config.TargetRole,
			input.TargetRiderID, input.TargetStoreID, input.TargetProfileID, config.ScoreDelta)
		if err != nil {
			return err
		}
		return b.applyBanIfNeeded(ctx, newScore, config.TargetRole, input.TargetRiderID, input.TargetStoreID, input.TargetProfileID)
	})
}

func (b *BehaviorScoreUsecaseImpl) RecordEventInTx(ctx context.Context, input *usecase.RecordBehaviorScoreInput) error {
	if input == nil {
		return errors.New("input is required")
	}
	config := types.GetBehaviorEventConfig(input.EventCode)
	if config == nil {
		return errors.New("invalid or unknown event_code")
	}
	switch config.TargetRole {
	case types.RoleTypeRider:
		if input.TargetRiderID == nil {
			return errors.New("target_rider_id required for rider event")
		}
		if input.TargetStoreID != nil || input.TargetProfileID != nil {
			return errors.New("exactly one target must be set")
		}
	case types.RoleTypeStore:
		if input.TargetStoreID == nil {
			return errors.New("target_store_id required for store event")
		}
		if input.TargetRiderID != nil || input.TargetProfileID != nil {
			return errors.New("exactly one target must be set")
		}
	case types.RoleTypeUser:
		if input.TargetProfileID == nil {
			return errors.New("target_profile_id required for user event")
		}
		if input.TargetRiderID != nil || input.TargetStoreID != nil {
			return errors.New("exactly one target must be set")
		}
	}

	event := &entity.BehaviorScoreEvent{
		EventCode:       input.EventCode,
		OrderID:         input.OrderID,
		TargetRiderID:   input.TargetRiderID,
		TargetStoreID:   input.TargetStoreID,
		TargetProfileID: input.TargetProfileID,
		ScoreDelta:      config.ScoreDelta,
		Comment:         input.Comment,
	}

	if err := b.behaviorScoreEventRepo.Create(ctx, event); err != nil {
		return err
	}
	newScore, err := b.behaviorScoreEventRepo.AddBehaviorScoreDelta(ctx, config.TargetRole,
		input.TargetRiderID, input.TargetStoreID, input.TargetProfileID, config.ScoreDelta)
	if err != nil {
		return err
	}
	return b.applyBanIfNeeded(ctx, newScore, config.TargetRole, input.TargetRiderID, input.TargetStoreID, input.TargetProfileID)
}

// applyBanIfNeeded updates the target's BannedUntil and BanOccurrenceIndex when newScore < 50 and current ban has expired (or no prior ban).
func (b *BehaviorScoreUsecaseImpl) applyBanIfNeeded(ctx context.Context, newScore int64, targetRole types.RoleType, riderID *int64, storeID *int64, profileID *uuid.UUID) error {
	if newScore >= types.BehaviorScoreBanThreshold {
		return nil
	}
	now := time.Now().UTC()
	var currentOccurrence int
	var stillBanned bool
	switch targetRole {
	case types.RoleTypeRider:
		if riderID == nil {
			return errors.New("rider_id required")
		}
		rider, err := b.riderRepo.FindByID(ctx, *riderID)
		if err != nil {
			return err
		}
		if rider == nil {
			return nil
		}
		currentOccurrence = rider.BanOccurrenceIndex
		stillBanned = rider.BannedUntil != nil && rider.BannedUntil.After(now)
	case types.RoleTypeStore:
		if storeID == nil {
			return errors.New("store_id required")
		}
		store, err := b.storeRepo.FindStoreByStoreID(ctx, *storeID)
		if err != nil {
			return err
		}
		if store == nil {
			return nil
		}
		currentOccurrence = store.BanOccurrenceIndex
		stillBanned = store.BannedUntil != nil && store.BannedUntil.After(now)
	case types.RoleTypeUser:
		if profileID == nil {
			return errors.New("profile_id required")
		}
		profile, err := b.profileRepo.FindByProfileID(ctx, *profileID)
		if err != nil {
			return err
		}
		if profile == nil {
			return nil
		}
		currentOccurrence = profile.BanOccurrenceIndex
		stillBanned = profile.BannedUntil != nil && profile.BannedUntil.After(now)
	}
	if stillBanned {
		return nil
	}
	nextOccurrence := currentOccurrence + 1
	if nextOccurrence > types.BehaviorBanOccurrencePermanent {
		nextOccurrence = types.BehaviorBanOccurrencePermanent
	}
	var bannedUntil *time.Time
	if nextOccurrence < types.BehaviorBanOccurrencePermanent {
		days := types.BehaviorBanDurationDays[nextOccurrence-1]
		t := now.AddDate(0, 0, days)
		bannedUntil = &t
	}
	up := map[string]interface{}{
		"banned_until":         bannedUntil,
		"ban_occurrence_index": nextOccurrence,
	}
	switch targetRole {
	case types.RoleTypeRider:
		return b.riderRepo.UpdateFields(ctx, *riderID, up)
	case types.RoleTypeStore:
		return b.storeRepo.UpdateFields(ctx, *storeID, up)
	case types.RoleTypeUser:
		profile, err := b.profileRepo.FindByProfileID(ctx, *profileID)
		if err != nil || profile == nil {
			return err
		}
		profile.BannedUntil = bannedUntil
		profile.BanOccurrenceIndex = nextOccurrence
		return b.profileRepo.Update(ctx, profile)
	}
	return nil
}

// ProcessExpiredBans finds expired bans on profile/rider/store, sets behavior_score to 60 and clears banned_until.
func (b *BehaviorScoreUsecaseImpl) ProcessExpiredBans(ctx context.Context) error {
	restoreScore := types.BehaviorScoreRestoreAfterBan
	profileIDs, err := b.profileRepo.FindProfileIDsWithExpiredBan(ctx)
	if err != nil {
		return err
	}
	for _, id := range profileIDs {
		profile, err := b.profileRepo.FindByProfileID(ctx, id)
		if err != nil || profile == nil {
			continue
		}
		profile.BehaviorScore = int64(restoreScore)
		profile.BannedUntil = nil
		if err := b.profileRepo.Update(ctx, profile); err != nil {
			return err
		}
	}
	riderIDs, err := b.riderRepo.FindRiderIDsWithExpiredBan(ctx)
	if err != nil {
		return err
	}
	for _, id := range riderIDs {
		if err := b.riderRepo.UpdateFields(ctx, id, map[string]interface{}{
			"behavior_score": restoreScore,
			"banned_until":   nil,
		}); err != nil {
			return err
		}
	}
	storeIDs, err := b.storeRepo.FindStoreIDsWithExpiredBan(ctx)
	if err != nil {
		return err
	}
	for _, id := range storeIDs {
		if err := b.storeRepo.UpdateFields(ctx, id, map[string]interface{}{
			"behavior_score": restoreScore,
			"banned_until":   nil,
		}); err != nil {
			return err
		}
	}
	return nil
}

// ListEventsByOrderID implements usecase.BehaviorScoreUsecase.
func (b *BehaviorScoreUsecaseImpl) ListEventsByOrderID(ctx context.Context, orderID int64) ([]*entity.BehaviorScoreEvent, error) {
	return b.behaviorScoreEventRepo.FindByOrderID(ctx, orderID)
}

// ExistsEventByOrderAndCode implements usecase.BehaviorScoreUsecase.
func (b *BehaviorScoreUsecaseImpl) ExistsEventByOrderAndCode(ctx context.Context, orderID int64, eventCode string) (bool, error) {
	return b.behaviorScoreEventRepo.ExistsByOrderIDAndCode(ctx, orderID, eventCode)
}

func behaviorDeductionTargetRole(e *entity.BehaviorScoreEvent) types.RoleType {
	switch {
	case e.TargetProfileID != nil:
		return types.RoleTypeUser
	case e.TargetRiderID != nil:
		return types.RoleTypeRider
	case e.TargetStoreID != nil:
		return types.RoleTypeStore
	default:
		return types.RoleType("")
	}
}

// FindBehaviorScoreDeductionLogsPagination implements usecase.BehaviorScoreUsecase.
func (b *BehaviorScoreUsecaseImpl) FindBehaviorScoreDeductionLogsPagination(ctx context.Context, req *model.FindBehaviorScoreDeductionLogsPaginationRequest) (*model.FindBehaviorScoreDeductionLogsPaginationResponse, error) {
	if req == nil || !req.IsOffsetPagination() {
		return nil, exceptions.NewBadRequestError(constants.MsgInvalidInput)
	}
	events, totalCount, err := b.behaviorScoreEventRepo.FindDeductionEventsWithOffsetPagination(ctx, req.GetOffsetOptions())
	if err != nil {
		if errors.Is(err, repository.ErrInvalidBehaviorScoreEventQueryField) {
			return nil, exceptions.NewBadRequestError(constants.MsgInvalidBehaviorScoreQueryField)
		}
		if errors.Is(err, repository.ErrInvalidBehaviorScoreEventQuerySyntax) {
			return nil, exceptions.NewBadRequestError(constants.MsgInvalidInput)
		}
		slog.Error("FindDeductionEventsWithOffsetPagination failed", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}
	out := make([]model.BehaviorScoreDeductionLogResponse, 0, len(events))
	for _, e := range events {
		out = append(out, model.BehaviorScoreDeductionLogResponse{
			BehaviorScoreEventID: e.BehaviorScoreEventID,
			EventCode:            e.EventCode,
			EventTitle:           types.GetBehaviorEventTitle(e.EventCode),
			EventDescription:     types.GetBehaviorEventDescription(e.EventCode),
			ScoreDelta:           e.ScoreDelta,
			Comment:              e.Comment,
			CreatedAt:            e.CreatedAt,
			TargetRole:           behaviorDeductionTargetRole(e),
			TargetProfileID:      e.TargetProfileID,
			TargetRiderID:        e.TargetRiderID,
			TargetStoreID:        e.TargetStoreID,
		})
	}
	resp := &model.FindBehaviorScoreDeductionLogsPaginationResponse{Events: out}
	resp.Pagination = offset_pagination.NewOffsetPaginationDto(int(totalCount), req.GetOffsetOptions())
	return resp, nil
}
