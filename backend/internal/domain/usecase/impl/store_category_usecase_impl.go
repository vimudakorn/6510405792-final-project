package usecase

import (
	"context"
	"strings"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type StoreCategoryUsecaseImpl struct {
	storeCategoryRepo repository.StoreCategoryRepository
	adminRepo         repository.AdminRepository
}

func NewStoreCategoryUsecaseImpl(storeCategoryRepo repository.StoreCategoryRepository, adminRepo repository.AdminRepository) usecase.StoreCategoryUsecase {
	return &StoreCategoryUsecaseImpl{storeCategoryRepo: storeCategoryRepo, adminRepo: adminRepo}
}

// ListStoreCategories returns all active store categories.
func (s *StoreCategoryUsecaseImpl) ListStoreCategories(ctx context.Context) ([]*model.StoreCategoryResponse, error) {
	categories, err := s.storeCategoryRepo.FindAll(ctx)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgFindStoreCategoriesFailed)
	}
	out := make([]*model.StoreCategoryResponse, 0, len(categories))
	for _, c := range categories {
		out = append(out, &model.StoreCategoryResponse{
			StoreCategoryID: c.StoreCategoryID,
			CategoryName:    c.CategoryName,
			CategoryDesc:    c.CategoryDesc,
		})
	}
	return out, nil
}

// CreateStoreCategory implements usecase.StoreCategoryUsecase.
func (s *StoreCategoryUsecaseImpl) CreateStoreCategory(ctx context.Context, req *model.StoreCategoryCreateRequest) error {
	// check role admin?
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	admin, err := s.adminRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgAdminCannotFound)
	}
	if admin == nil {
		return exceptions.NewForbiddenError(constants.MsgInvalidAdminRole)
	}

	if strings.TrimSpace(req.CategoryName) == "" {
		return exceptions.NewBadRequestError(constants.MsgStoreCategoryNameIsInvalid)
	}

	storeCategory := &entity.StoreCategory{
		CategoryName: req.CategoryName,
		CategoryDesc: req.CategoryDesc,
	}

	if err := s.storeCategoryRepo.CreateStoreCategory(ctx, storeCategory); err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreCategoryCreatedFail)
	}
	return nil
}

// UpdateStoreCategory implements usecase.StoreCategoryUsecase.
func (s *StoreCategoryUsecaseImpl) UpdateStoreCategory(ctx context.Context, storeCategoryID int64, req *model.StoreCategoryUpdateRequest) error {
	// check is admin
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	admin, err := s.adminRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgAdminCannotFound)
	}
	if admin == nil {
		return exceptions.NewForbiddenError(constants.MsgInvalidAdminRole)
	}

	// validate existing storeCategoryID
	storeCategory, err := s.storeCategoryRepo.FindByStoreCategoryID(ctx, storeCategoryID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreCategoryCannotFound)
	}
	if storeCategory == nil {
		return exceptions.NewNotFoundError(constants.MsgStoreCategoryNotFound)
	}

	if strings.TrimSpace(req.CategoryName) == "" {
		return exceptions.NewBadRequestError(constants.MsgStoreCategoryNameIsInvalid)
	}

	storeCategory.CategoryName = req.CategoryName
	storeCategory.CategoryDesc = req.CategoryDesc

	if err := s.storeCategoryRepo.UpdateStoreCategory(ctx, storeCategory); err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreCategoryUpdatedFail)
	}
	return nil
}

// DeleteStoreCategory implements usecase.StoreCategoryUsecase.
func (s *StoreCategoryUsecaseImpl) DeleteStoreCategory(ctx context.Context, storeCategoryID int64) error {
	// role checker
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	admin, err := s.adminRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgAdminCannotFound)
	}
	if admin == nil {
		return exceptions.NewForbiddenError(constants.MsgInvalidAdminRole)
	}

	storeCategory, err := s.storeCategoryRepo.FindByStoreCategoryID(ctx, storeCategoryID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreCategoryCannotFound)
	}
	if storeCategory == nil {
		return exceptions.NewNotFoundError(constants.MsgStoreCategoryNotFound)
	}

	if err := s.storeCategoryRepo.HardDelete(ctx, storeCategoryID); err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreCategoryDeletedFail)
	}
	return nil
}
