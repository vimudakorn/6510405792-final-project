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
)

type FoodCategoryUsecaseImpl struct {
	foodCategoryRepo repository.FoodCategoryRepository
	adminRepo        repository.AdminRepository
}

func NewFoodCategoryUsecaseImpl(foodCategoryRepo repository.FoodCategoryRepository, adminRepo repository.AdminRepository) usecase.FoodCategoryUsecase {
	return &FoodCategoryUsecaseImpl{foodCategoryRepo: foodCategoryRepo, adminRepo: adminRepo}
}

// CreateFoodCategory implements usecase.FoodCategoryUsecase.
func (f *FoodCategoryUsecaseImpl) CreateFoodCategory(ctx context.Context, req *model.FoodCategoryCreateRequest) error {
	// // check role admin
	// profileID, err := utils.GetProfileIDFromContext(ctx)
	// if err != nil {
	// 	return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	// }

	// admin, err := f.adminRepo.FindByProfileID(ctx, profileID)
	// if err != nil {
	// 	return exceptions.NewInternalServerError(constants.MsgAdminCannotFound)
	// }
	// if admin == nil {
	// 	return exceptions.NewForbiddenError(constants.MsgInvalidAdminRole)
	// }

	if strings.TrimSpace(req.FoodCategoryName) == "" {
		return exceptions.NewBadRequestError(constants.MsgFoodCategoryNameIsInvalid)
	}

	foodCategory := &entity.FoodCategory{
		FoodCategoryName:        req.FoodCategoryName,
		FoodCategoryDescription: req.FoodCategoryDescription,
	}

	if err := f.foodCategoryRepo.CreateFoodCategory(ctx, foodCategory); err != nil {
		return exceptions.NewInternalServerError(constants.MsgFoodCategoryCreatedFail)
	}

	return nil
}

// UpdateFoodCategory implements usecase.FoodCategoryUsecase.
func (f *FoodCategoryUsecaseImpl) UpdateFoodCategory(ctx context.Context, foodCategoryID int64, req *model.FoodCategoryUpdateRequest) error {
	// // check role admin
	// profileID, err := utils.GetProfileIDFromContext(ctx)
	// if err != nil {
	// 	return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	// }

	// admin, err := f.adminRepo.FindByProfileID(ctx, profileID)
	// if err != nil {
	// 	return exceptions.NewInternalServerError(constants.MsgAdminCannotFound)
	// }
	// if admin == nil {
	// 	return exceptions.NewForbiddenError(constants.MsgInvalidAdminRole)
	// }

	// validate existing foodCategoryID
	foodCategory, err := f.foodCategoryRepo.FindByFoodCategoryID(ctx, foodCategoryID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgFoodCategoryCannotFound)
	}
	if foodCategory == nil {
		return exceptions.NewNotFoundError(constants.MsgFoodCategoryNotFound)
	}

	if strings.TrimSpace(req.FoodCategoryName) == "" {
		return exceptions.NewBadRequestError(constants.MsgFoodCategoryNameIsInvalid)
	}

	foodCategory.FoodCategoryName = req.FoodCategoryName
	foodCategory.FoodCategoryDescription = req.FoodCategoryDescription

	if err := f.foodCategoryRepo.UpdateFoodCategory(ctx, foodCategory); err != nil {
		return exceptions.NewInternalServerError(constants.MsgFoodCategoryUpdatedFail)
	}

	return nil
}

// DeleteFoodCategory implements usecase.FoodCategoryUsecase.
func (f *FoodCategoryUsecaseImpl) DeleteFoodCategory(ctx context.Context, foodCategoryID int64) error {
	// // check role admin
	// profileID, err := utils.GetProfileIDFromContext(ctx)
	// if err != nil {
	// 	return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	// }

	// admin, err := f.adminRepo.FindByProfileID(ctx, profileID)
	// if err != nil {
	// 	return exceptions.NewInternalServerError(constants.MsgAdminCannotFound)
	// }
	// if admin == nil {
	// 	return exceptions.NewForbiddenError(constants.MsgInvalidAdminRole)
	// }

	foodCategory, err := f.foodCategoryRepo.FindByFoodCategoryID(ctx, foodCategoryID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgFoodCategoryCannotFound)
	}
	if foodCategory == nil {
		return exceptions.NewNotFoundError(constants.MsgFoodCategoryNotFound)
	}

	if err := f.foodCategoryRepo.HardDelete(ctx, foodCategoryID); err != nil {
		return exceptions.NewInternalServerError(constants.MsgFoodCategoryDeletedFail)
	}

	return nil
}
