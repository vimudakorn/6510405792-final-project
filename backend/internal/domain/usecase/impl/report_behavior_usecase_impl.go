package usecase

import (
	"context"
	"log/slog"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type ReportBehaviorUsecaseImpl struct {
	reportBehaviorRepo repository.ReportBehaviorRepository
	orderRepo          repository.OrderRepository
	storeRepo          repository.StoreRepository
	riderRepo          repository.RiderRepository
	profileRepo        repository.ProfileRepository
	txManger           service.TransactionService
}

func NewReportBehaviorUsecaseImpl(reportBehaviorRepo repository.ReportBehaviorRepository, orderRepo repository.OrderRepository, storeRepo repository.StoreRepository, riderRepo repository.RiderRepository, profileRepo repository.ProfileRepository, txManger service.TransactionService) usecase.ReportBehaviorUsecase {
	return &ReportBehaviorUsecaseImpl{reportBehaviorRepo: reportBehaviorRepo, orderRepo: orderRepo, storeRepo: storeRepo, riderRepo: riderRepo, profileRepo: profileRepo, txManger: txManger}
}

// CreateReport implements usecase.ReportBehaviorUsecase.
func (r *ReportBehaviorUsecaseImpl) CreateReport(ctx context.Context, req *model.ReportBehaviorCreateRequest) error {
	if err := r.txManger.Do(ctx, func(ctx context.Context) error {
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		reportBehavior, err := r.reportBehaviorRepo.FindByOrderAndReporter(ctx, req.OrderID, profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgReportBehaviorCannotFound)
		}
		if reportBehavior != nil {
			return exceptions.NewBadRequestError(constants.MsgReportBehaviorDuplicate)
		}

		// check orderID
		order, err := r.orderRepo.FindOrderByID(ctx, req.OrderID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgOrderCannotFound)
		}
		if order == nil {
			return exceptions.NewNotFoundError(constants.MsgOrderNotFound)
		}

		// check reporter and target can not be same role
		if req.ReporterRole == req.ReportTo {
			return exceptions.NewBadRequestError(constants.MsgInvalidReportBehaviorRole)
		}

		// check order type = transport -> reportTo = rider? => failed
		if order.OrderType != types.TransportTypeDelivery && (req.ReporterRole == constants.RoleRider || req.ReportTo == constants.RoleRider) {
			return exceptions.NewBadRequestError(constants.MsgInvalidReportBehaviorRole)
		}

		// check id of reporter and target
		switch req.ReporterRole {
		case constants.RoleUser:
			if order.ProfileID != profileID {
				return exceptions.NewBadRequestError(constants.MsgInvalidReportBehaviorReporter)
			}

		case constants.RoleStore:
			store, err := r.storeRepo.FindStoreByProfileID(ctx, profileID)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
			}
			if store == nil {
				return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
			}

			if order.StoreID != store.StoreID {
				return exceptions.NewBadRequestError(constants.MsgInvalidReportBehaviorTarget)
			}

		case constants.RoleRider:
			rider, err := r.riderRepo.FindByProfileID(ctx, profileID)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgRiderCannotFound)
			}
			if rider == nil {
				return exceptions.NewNotFoundError(constants.MsgRiderNotFound)
			}

			if order.RiderID == nil || *order.RiderID != rider.RiderID {
				return exceptions.NewBadRequestError(constants.MsgInvalidReportBehaviorTarget)
			}

		default:
			// invalid or unsupported role
			return exceptions.NewBadRequestError(constants.MsgInvalidReporterRole)
		}

		if req.Score < constants.MinRangeOfScoreReportBehavior || req.Score > constants.MaxRangeOfScoreReportBehavior {
			return exceptions.NewBadRequestError(constants.MsgInvalidReportBehaviorScore)
		}

		report := &entity.ReportBehavior{
			OrderID:      req.OrderID,
			Reporter:     profileID,
			ReporterRole: req.ReporterRole,
			TargetRole:   req.ReportTo,
			Comment:      req.Comment,
			Score:        req.Score,
		}

		switch req.ReportTo {
		case constants.RoleUser:
			report.Customer = &order.ProfileID
		case constants.RoleRider:
			report.Rider = order.RiderID
		case constants.RoleStore:
			report.Store = &order.StoreID
		default:
			return exceptions.NewBadRequestError(constants.MsgInvalidReportBehaviorTarget)
		}

		if err := r.reportBehaviorRepo.Create(ctx, report); err != nil {
			return exceptions.NewInternalServerError(constants.MsgReportBehaviorCreatedFail)
		}

		// update review count in store
		if req.ReporterRole == constants.RoleUser && req.ReportTo == constants.RoleStore {
			if err := r.storeRepo.AddReviewCount(ctx, order.StoreID); err != nil {
				return exceptions.NewInternalServerError(constants.MsgStoreUpdatedFail)
			}
		}

		return nil
	}); err != nil {
		return exceptions.NewInternalServerError(constants.MsgReportBehaviorCreatedFail)
	}
	return nil
}

// FindReportBehaviorPagination implements usecase.ReportBehaviorUsecase.
func (r *ReportBehaviorUsecaseImpl) FindReportBehaviorPagination(ctx context.Context, req *model.FindReportBehaviorPaginationRequest) (*model.FindReportBehaviorPaginationResponse, error) {
	var reports []*entity.ReportBehavior
	var totalCount int64
	var err error

	// Execute pagination based on type
	if req.IsOffsetPagination() {
		reports, totalCount, err = r.reportBehaviorRepo.FindReportBehaviorWithOffsetPagination(ctx, req.GetOffsetOptions())
	} else {
		return nil, exceptions.NewBadRequestError("Invalid pagination type")
	}

	if err != nil {
		slog.Error("Error finding reports with pagination", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	// Convert entities to response models
	reportBehaviorResponses := make([]model.ReportBehaviorResponse, len(reports))
	for i, report := range reports {

		reporter, err := r.profileRepo.FindByProfileID(ctx, report.Reporter)
		if err != nil {
			return nil, exceptions.NewInternalServerError(constants.MsgProfileCannotFound)
		}
		if reporter == nil {
			return nil, exceptions.NewNotFoundError(constants.MsgProfileNotFound)
		}

		reporterInfo := model.ReporterInfoResponse{
			ReporterID:   reporter.ProfileID,
			ReporterName: reporter.FirstName + " " + reporter.LastName,
			ReporterRole: report.ReporterRole,
		}

		targetInfo := model.TargetResponse{
			TargetRole: report.TargetRole,
		}

		switch report.TargetRole {
		case types.RoleTypeUser:
			if report.Customer == nil {
				return nil, exceptions.NewInternalServerError(constants.MsgInvalidReportBehaviorRole)
			}
			targetInfo.TargetID = *report.Customer
			customerProifle, err := r.profileRepo.FindByProfileID(ctx, *report.Customer)
			if err != nil {
				return nil, exceptions.NewInternalServerError(constants.MsgProfileCannotFound)
			}
			if customerProifle == nil {
				return nil, exceptions.NewNotFoundError(constants.MsgProfileNotFound)
			}
			targetInfo.TargetName = customerProifle.GetFullName()

		case types.RoleTypeRider:
			rider, err := r.riderRepo.FindByID(ctx, *report.Rider)
			if err != nil {
				return nil, exceptions.NewInternalServerError(constants.MsgRiderCannotFound)
			}
			targetInfo.TargetID = rider.ProfileID
			targetInfo.TargetName = rider.Profile.GetFullName()

		case types.RoleTypeStore:
			store, err := r.storeRepo.FindStoreByStoreID(ctx, *report.Store)
			if err != nil {
				return nil, exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
			}
			targetInfo.TargetID = store.ProfileID
			targetInfo.TargetName = store.Profile.GetFullName()

		default:
			return nil, exceptions.NewBadRequestError(constants.MsgInvalidReportBehaviorRole)
		}

		reportBehaviorResponses[i] = model.ReportBehaviorResponse{
			ReportBehaviorID: report.ReportBehaviorID,
			OrderID:          report.OrderID,
			ReporterInfo:     reporterInfo,
			TargetInfo:       targetInfo,
			Comment:          &report.Comment,
			Score:            report.Score,
		}
	}

	// Create response with universal pagination
	response := &model.FindReportBehaviorPaginationResponse{
		ReportBehaviors: reportBehaviorResponses,
	}

	if req.IsOffsetPagination() {
		// Create offset pagination metadata
		offsetPagination := offset_pagination.NewOffsetPaginationDto(
			int(totalCount),
			req.GetOffsetOptions(),
		)

		response.Pagination = offsetPagination
	}

	return response, nil
}
