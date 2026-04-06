package usecase

import (
	"context"
	"log/slog"
	"time"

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

type ReviewUsecaseImpl struct {
	orderRepo       repository.OrderRepository
	storeRepo       repository.StoreRepository
	storeReviewRepo repository.StoreReviewRepository
	riderReviewRepo repository.RiderReviewRepository
	riderRepo       repository.RiderRepository
	txManager       service.TransactionService
}

func NewReviewUsecaseImpl(
	orderRepo repository.OrderRepository,
	storeRepo repository.StoreRepository,
	storeReviewRepo repository.StoreReviewRepository,
	riderReviewRepo repository.RiderReviewRepository,
	riderRepo repository.RiderRepository,
	txManager service.TransactionService,
) usecase.ReviewUsecase {
	return &ReviewUsecaseImpl{
		orderRepo:       orderRepo,
		storeRepo:       storeRepo,
		storeReviewRepo: storeReviewRepo,
		riderReviewRepo: riderReviewRepo,
		riderRepo:       riderRepo,
		txManager:       txManager,
	}
}

func (r *ReviewUsecaseImpl) CreateStoreReview(ctx context.Context, req *model.CreateStoreReviewRequest) (*model.CreateStoreReviewResponse, error) {
	var resp *model.CreateStoreReviewResponse

	if err := r.txManager.Do(ctx, func(ctx context.Context) error {
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		order, err := r.orderRepo.FindOrderByID(ctx, req.OrderID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgOrderCannotFound)
		}
		if order == nil {
			return exceptions.NewNotFoundError(constants.MsgOrderNotFound)
		}

		if order.ProfileID != profileID {
			return exceptions.NewForbiddenError(constants.MsgForbidden)
		}

		if order.Status != types.OrderStatusTypeCompleted {
			return exceptions.NewBadRequestError(constants.MsgReviewOrderNotCompleted)
		}

		reviewWindowStart := order.UpdatedAt
		if order.CompletedAt != nil {
			reviewWindowStart = *order.CompletedAt
		}
		if time.Now().After(reviewWindowStart.Add(72 * time.Hour)) {
			return exceptions.NewBadRequestError(constants.MsgReviewExpired)
		}

		existing, err := r.storeReviewRepo.FindByOrderAndReviewer(ctx, order.OrderID, profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalServerError)
		}
		if existing != nil {
			return exceptions.NewConflictError(constants.MsgReviewAlreadyReviewed)
		}

		review := &entity.StoreReview{
			OrderID:           order.OrderID,
			ReviewerProfileID: profileID,
			StoreID:           order.StoreID,
			Stars:             req.Stars,
			Comment:           req.Comment,
		}

		if err := r.storeReviewRepo.Create(ctx, review); err != nil {
			return exceptions.NewInternalServerError(constants.MsgReviewCreateFailed)
		}

		avg, count, err := r.storeReviewRepo.GetStoreRatingStats(ctx, order.StoreID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalServerError)
		}

		if err := r.storeRepo.UpdateFields(ctx, order.StoreID, map[string]interface{}{
			"rating":        avg,
			"review_count": count,
		}); err != nil {
			return exceptions.NewInternalServerError(constants.MsgStoreUpdatedFail)
		}

		resp = &model.CreateStoreReviewResponse{
			StoreReviewID: review.StoreReviewID,
			StoreID:       order.StoreID,
			AvgRating:     avg,
			ReviewCount:   count,
		}
		return nil
	}); err != nil {
		return nil, err
	}

	return resp, nil
}

func (r *ReviewUsecaseImpl) CreateRiderReview(ctx context.Context, req *model.CreateRiderReviewRequest) (*model.CreateRiderReviewResponse, error) {
	var resp *model.CreateRiderReviewResponse

	if err := r.txManager.Do(ctx, func(ctx context.Context) error {
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		order, err := r.orderRepo.FindOrderByID(ctx, req.OrderID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgOrderCannotFound)
		}
		if order == nil {
			return exceptions.NewNotFoundError(constants.MsgOrderNotFound)
		}

		if order.ProfileID != profileID {
			return exceptions.NewForbiddenError(constants.MsgForbidden)
		}

		if order.Status != types.OrderStatusTypeCompleted {
			return exceptions.NewBadRequestError(constants.MsgReviewOrderNotCompleted)
		}

		reviewWindowStart := order.UpdatedAt
		if order.CompletedAt != nil {
			reviewWindowStart = *order.CompletedAt
		}
		if time.Now().After(reviewWindowStart.Add(72 * time.Hour)) {
			return exceptions.NewBadRequestError(constants.MsgReviewExpired)
		}

		if order.OrderType != types.TransportTypeDelivery || order.RiderID == nil {
			return exceptions.NewBadRequestError(constants.MsgReviewRiderNotAllowed)
		}

		existing, err := r.riderReviewRepo.FindByOrderAndReviewer(ctx, order.OrderID, profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalServerError)
		}
		if existing != nil {
			return exceptions.NewConflictError(constants.MsgReviewAlreadyReviewed)
		}

		review := &entity.RiderReview{
			OrderID:           order.OrderID,
			ReviewerProfileID: profileID,
			RiderID:           *order.RiderID,
			Stars:             req.Stars,
			Comment:           req.Comment,
		}

		if err := r.riderReviewRepo.Create(ctx, review); err != nil {
			return exceptions.NewInternalServerError(constants.MsgReviewCreateFailed)
		}

		avg, count, err := r.riderReviewRepo.GetRiderRatingStats(ctx, *order.RiderID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalServerError)
		}

		if err := r.riderRepo.UpdateFields(ctx, *order.RiderID, map[string]interface{}{
			"rating": avg,
		}); err != nil {
			return exceptions.NewInternalServerError(constants.MsgRiderUpdatedFail)
		}

		resp = &model.CreateRiderReviewResponse{
			RiderReviewID: review.RiderReviewID,
			RiderID:       *order.RiderID,
			AvgRating:     avg,
			ReviewCount:   count,
		}
		return nil
	}); err != nil {
		return nil, err
	}

	return resp, nil
}

func (r *ReviewUsecaseImpl) FindStoreReviewPagination(ctx context.Context, req *model.FindStoreReviewPaginationRequest) (*model.FindStoreReviewPaginationResponse, error) {
	if !req.IsOffsetPagination() {
		return nil, exceptions.NewBadRequestError("Invalid pagination type")
	}
	reviews, totalCount, err := r.storeReviewRepo.FindByStoreIDWithOffsetPagination(ctx, req.StoreID, req.GetOffsetOptions())
	if err != nil {
		slog.Error("FindStoreReviewPagination: repo error", "store_id", req.StoreID, "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgFindStoreReviewsFailed)
	}
	items := make([]model.StoreReviewItemResponse, len(reviews))
	for i, rev := range reviews {
		reviewerName := ""
		if rev.Profile != nil {
			reviewerName = rev.Profile.GetFullName()
		}
		createdAt := ""
		if !rev.CreatedAt.IsZero() {
			createdAt = rev.CreatedAt.Format("2006-01-02 15:04:05")
		}
		items[i] = model.StoreReviewItemResponse{
			StoreReviewID: rev.StoreReviewID,
			OrderID:      rev.OrderID,
			Stars:        rev.Stars,
			Comment:      rev.Comment,
			ReviewerName:  reviewerName,
			CreatedAt:    createdAt,
		}
	}
	resp := &model.FindStoreReviewPaginationResponse{
		StoreReviews: items,
	}
	resp.Pagination = offset_pagination.NewOffsetPaginationDto(int(totalCount), req.GetOffsetOptions())
	return resp, nil
}
