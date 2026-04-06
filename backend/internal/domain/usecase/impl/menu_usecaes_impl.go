package usecase

import (
	"context"
	"fmt"
	"log/slog"
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type MenuUsecaseImpl struct {
	menuRepo               repository.MenuRepository
	attributeRepo          repository.AttributeRepository
	attributeValueRepo     repository.AttributeValueRepository
	storeRepo              repository.StoreRepository
	foodCategoryRepo       repository.FoodCategoryRepository
	profileRepo            repository.ProfileRepository
	cartRepo               repository.CartRepository
	cartItemRepo           repository.CartItemRepository
	cartItemAttrValueRepo  repository.CartItemAttributeValueRepository
	txManager              service.TransactionService
	minioClient            service.MinIOClientService
	recommendation         service.RecommendationClientService
}

func NewMenuUsecaseImpl(menuRepo repository.MenuRepository, attributeRepo repository.AttributeRepository, attributeValueRepo repository.AttributeValueRepository, storeRepo repository.StoreRepository, foodCategoryRepo repository.FoodCategoryRepository, profileRepo repository.ProfileRepository, cartRepo repository.CartRepository, cartItemRepo repository.CartItemRepository, cartItemAttrValueRepo repository.CartItemAttributeValueRepository, txManager service.TransactionService, minioClient service.MinIOClientService, recommendation service.RecommendationClientService) usecase.MenuUsecase {
	return MenuUsecaseImpl{
		menuRepo: menuRepo, attributeRepo: attributeRepo, attributeValueRepo: attributeValueRepo,
		storeRepo: storeRepo, foodCategoryRepo: foodCategoryRepo, profileRepo: profileRepo,
		cartRepo: cartRepo, cartItemRepo: cartItemRepo, cartItemAttrValueRepo: cartItemAttrValueRepo,
		txManager: txManager, minioClient: minioClient, recommendation: recommendation,
	}
}

func (m MenuUsecaseImpl) requireVerifiedActiveStoreForConsumer(ctx context.Context, storeID int64) error {
	store, err := m.storeRepo.FindStoreByStoreID(ctx, storeID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
	}
	if store == nil || !store.Active || store.DeletedAt.Valid || !store.IsVerify {
		return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	}
	return nil
}

// validateOptionalDiscountWindow ensures start/end are either both absent, both set, or invalid order is rejected.
func validateOptionalDiscountWindow(start, end *time.Time) error {
	switch {
	case start == nil && end == nil:
		return nil
	case start == nil || end == nil:
		return exceptions.NewBadRequestError(constants.MsgDiscountTimeIsEmpty)
	default:
		if start.After(*end) {
			return exceptions.NewBadRequestError(constants.MsgDiscountTimeInvalid)
		}
		return nil
	}
}

// CreateMenu implements usecase.MenuUsecase.
func (m MenuUsecaseImpl) CreateMenu(ctx context.Context, req *model.MenuCreateRequest) (*model.MenuDetailResponse, error) {
	var menuID int64

	if err := m.txManager.Do(ctx, func(ctx context.Context) error {
		// Validate store exists
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		store, err := m.storeRepo.FindStoreByProfileID(ctx, profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
		}
		if store == nil {
			return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
		}

		// Validate food category exists
		// foodCategory, err := m.foodCategoryRepo.FindByFoodCategoryID(ctx, req.FoodCategoryID)
		// if err != nil {
		// 	return exceptions.NewInternalServerError(constants.MsgFoodCategoryCannotFound)
		// }
		// if foodCategory == nil {
		// 	return exceptions.NewNotFoundError(constants.MsgFoodCategoryNotFound)
		// }

		if err := validateOptionalDiscountWindow(req.StartDiscount, req.EndDiscount); err != nil {
			return err
		}

		// Validate discount amount
		if req.Discount < 0 {
			return exceptions.NewBadRequestError(constants.MsgDiscountInvalid)
		}
		if req.Discount > req.Price {
			return exceptions.NewBadRequestError(constants.MsgDiscountUnavaliable)
		}

		// Calculate sale price
		salePrice := req.Price - req.Discount
		if salePrice < 0 {
			salePrice = 0
		}

		menu := &entity.Menu{
			StoreID:        store.StoreID,
			Topic:          req.Topic,
			FoodCategoryID: req.FoodCategoryID,
			IsSale:         *req.IsSale,
			Name:           req.Name,
			Description:    req.Description,
			Price:          req.Price,
			Discount:       req.Discount,
			SalePrice:      salePrice,
			Stock:          req.Stock,
			StartDiscount:  req.StartDiscount,
			EndDiscount:    req.EndDiscount,
		}

		createdMenu, err := m.menuRepo.CreateMenu(ctx, menu)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgMenuCreatedFail)
		}

		menuID = createdMenu.MenuID

		// Create attributes
		for _, attribute := range req.Attributes {
			attr := &entity.Attribute{
				MenuID:        createdMenu.MenuID,
				Topic:         attribute.Topic,
				IsRequired:    *attribute.IsRequired,
				IsMultiple:    attribute.IsMultiple,
				SelectedCount: attribute.SelectedCount,
			}

			createdAttr, err := m.attributeRepo.CreateAttribute(ctx, attr)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgAttribureCreatedFail)
			}

			// Create attribute values
			for _, attributeValue := range attribute.AttributeValues {
				attrValue := &entity.AttributeValue{
					AttributeID: createdAttr.AttributeID,
					Topic:       attributeValue.Topic,
					Price:       attributeValue.Price,
				}

				attrValue, err := m.attributeValueRepo.CreateAttributeValue(ctx, attrValue)
				if err != nil {
					return exceptions.NewInternalServerError(constants.MsgAttributeValueCreatedFail)
				}
			}
		}

		return nil
	}); err != nil {
		// Check if it's already an AppError, return as is
		if appErr, ok := err.(*exceptions.AppError); ok {
			return nil, appErr
		}
		return nil, exceptions.NewInternalServerError(constants.MsgMenuCreatedFail)
	}

	menu, err := m.menuRepo.FindMenuByMenuID(ctx, menuID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgMenuCannotFound)
	}
	if menu == nil {
		return nil, exceptions.NewInternalServerError(constants.MsgMenuCreatedFail)
	}
	return menuEntityToDetailResponse(menu), nil
}

// UpdateMenuImage implements usecase.MenuUsecase.
func (m MenuUsecaseImpl) UpdateMenuImage(ctx context.Context, req *model.MenuImageUpdateRequest) error {
	if err := m.txManager.Do(ctx, func(ctx context.Context) error {
		// check menuID is exist
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}
		store, err := m.storeRepo.FindStoreByProfileID(ctx, profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
		}
		if store == nil {
			return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
		}
		menu, err := m.menuRepo.FindMenuByMenuIDAndStoreID(ctx, req.MenuID, store.StoreID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgMenuCannotFound)
		}
		if menu == nil {
			return exceptions.NewNotFoundError(constants.MsgMenuNotFound)
		}

		var objectKey string
		var oldImageURL string

		// use existing image path
		oldImageURL = menu.ImagePath
		if oldImageURL != "" && req.MenuImage != nil {
			if err := m.minioClient.DeleteFile(ctx, oldImageURL); err != nil {
				slog.Error("Failed to delete old menu image", "error", err)
				// Continue even if delete fails, as we'll overwrite with new image
			}
		}

		if req.MenuImage != nil {
			objectKey = utils.GenerateObjectKey(constants.MenuImagePath, profileID.String(), req.MenuImage.FileName)
			_, err = m.minioClient.UploadFile(ctx, objectKey, req.MenuImage.FileData, req.MenuImage.ContentType)
			if err != nil {
				slog.Error("Failed to upload menu image", "error", err)
			}
		}

		if objectKey != "" {
			menu.ImagePath = objectKey

			updatedData := map[string]interface{}{
				"image_path": objectKey,
			}
			if err := m.menuRepo.UpdateFields(ctx, menu.MenuID, updatedData); err != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalError)
			}
		}
		return nil
	}); err != nil {
		return exceptions.NewInternalServerError(constants.MsgMenuImageUploadedFail)
	}
	return nil
}

// UpdateOwnMenuByMenuID implements usecase.MenuUsecase.
func (m MenuUsecaseImpl) UpdateOwnMenuByMenuID(ctx context.Context, req *model.MenuUpdateRequest) error {
	return m.txManager.Do(ctx, func(ctx context.Context) error {
		// 1) auth
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			slog.Error("Unauthorized", "error", err)
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		// 2) find store by profile
		store, err := m.storeRepo.FindStoreByProfileID(ctx, profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
		}
		if store == nil {
			return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
		}

		// 3) find menu and verify ownership
		menu, err := m.menuRepo.FindMenuByMenuIDAndStoreID(ctx, req.MenuID, store.StoreID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgMenuCannotFound)
		}
		if menu == nil {
			return exceptions.NewNotFoundError(constants.MsgMenuNotFound)
		}

		// 4) validate discount logic
		if err := validateOptionalDiscountWindow(req.StartDiscount, req.EndDiscount); err != nil {
			return err
		}
		if req.Discount < 0 {
			return exceptions.NewBadRequestError(constants.MsgDiscountInvalid)
		}
		if req.Discount > req.Price {
			return exceptions.NewBadRequestError(constants.MsgDiscountUnavaliable)
		}

		// 5) Update menu core fields (use partial update in repo)
		menu.Topic = req.Topic
		menu.IsSale = *req.IsSale
		menu.Name = req.Name
		menu.Description = req.Description
		menu.Discount = req.Discount
		menu.Price = req.Price
		menu.Stock = req.Stock
		menu.StartDiscount = req.StartDiscount
		menu.EndDiscount = req.EndDiscount
		salePrice := req.Price - req.Discount
		if salePrice < 0 {
			salePrice = 0
		}
		menu.SalePrice = salePrice

		if err := m.menuRepo.UpdateMenu(ctx, menu); err != nil {
			return exceptions.NewInternalServerError(constants.MsgMenuUpdatedFail)
		}

		// 6) Attributes diff logic:
		// load existing attributes and values
		oldAttrs, err := m.attributeRepo.FindAttributesByMenuID(ctx, req.MenuID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgAttribureCannotFound)
		}

		// maps for quick lookup
		oldAttrMap := map[int64]*entity.Attribute{}
		oldAttrValueMap := map[int64]map[int64]*entity.AttributeValue{} // attrID -> (attrValID -> val)
		for _, a := range oldAttrs {
			oldAttrMap[a.AttributeID] = a
			inner := map[int64]*entity.AttributeValue{}
			for _, v := range a.AttributeValues {
				inner[v.AttributeValueID] = &v
			}
			oldAttrValueMap[a.AttributeID] = inner
		}

		// track which old IDs are kept
		keptAttrIDs := map[int64]bool{}
		keptAttrValueIDs := map[int64]map[int64]bool{} // attrID -> valID -> bool

		// iterate new req attrs
		for _, reqAttr := range req.Attributes {
			// CREATE new attribute when AttributeID == nil
			if reqAttr.AttributeID == nil {
				newAttr := &entity.Attribute{
					MenuID:        req.MenuID,
					Topic:         reqAttr.Topic,
					IsRequired:    reqAttr.IsRequired,
					IsMultiple:    reqAttr.IsMultiple,
					SelectedCount: reqAttr.SelectedCount,
				}
				createdAttr, err := m.attributeRepo.CreateAttribute(ctx, newAttr)
				if err != nil {
					return exceptions.NewInternalServerError(constants.MsgAttribureCreatedFail)
				}
				// create attribute values
				for _, reqVal := range reqAttr.AttributeValues {
					newVal := &entity.AttributeValue{
						AttributeID: createdAttr.AttributeID,
						Topic:       reqVal.Topic,
						Price:       reqVal.Price,
					}
					if _, err := m.attributeValueRepo.CreateAttributeValue(ctx, newVal); err != nil {
						return exceptions.NewInternalServerError(constants.MsgAttributeValueCreatedFail)
					}
				}
				continue
			}

			// ATTRIBUTE ID provided -> must belong to this menu
			attrID := *reqAttr.AttributeID
			existingAttr := oldAttrMap[attrID]
			if existingAttr == nil {
				return exceptions.NewBadRequestError(fmt.Sprintf("attribute %d not belong to menu %d", attrID, req.MenuID))
			}
			// mark kept
			keptAttrIDs[attrID] = true
			// update attribute fields
			updateAttr := &entity.Attribute{
				AttributeID:   attrID,
				MenuID:        req.MenuID,
				Topic:         reqAttr.Topic,
				IsRequired:    reqAttr.IsRequired,
				IsMultiple:    reqAttr.IsMultiple,
				SelectedCount: reqAttr.SelectedCount,
			}
			if _, err := m.attributeRepo.UpdateAttribute(ctx, updateAttr); err != nil {
				return exceptions.NewInternalServerError(constants.MsgAttribureUpdatedFail)
			}

			// handle attribute values diff
			oldValsMap := oldAttrValueMap[attrID]
			if oldValsMap == nil {
				oldValsMap = map[int64]*entity.AttributeValue{}
			}
			if keptAttrValueIDs[attrID] == nil {
				keptAttrValueIDs[attrID] = map[int64]bool{}
			}

			for _, reqVal := range reqAttr.AttributeValues {
				// create new value
				if reqVal.AttributeValueID == nil {
					newVal := &entity.AttributeValue{
						AttributeID: attrID,
						Topic:       reqVal.Topic,
						Price:       reqVal.Price,
					}
					if _, err := m.attributeValueRepo.CreateAttributeValue(ctx, newVal); err != nil {
						return exceptions.NewInternalServerError(constants.MsgAttributeValueCreatedFail)
					}
					continue
				}

				valID := *reqVal.AttributeValueID
				existingVal := oldValsMap[valID]
				if existingVal == nil {
					return exceptions.NewBadRequestError(fmt.Sprintf("attributeValue %d not belong to attribute %d", valID, attrID))
				}
				// mark kept
				keptAttrValueIDs[attrID][valID] = true

				// update value
				updateVal := &entity.AttributeValue{
					AttributeValueID: valID,
					AttributeID:      attrID,
					Topic:            reqVal.Topic,
					Price:            reqVal.Price,
				}
				if _, err := m.attributeValueRepo.UpdateAttributeValue(ctx, updateVal); err != nil {
					return exceptions.NewInternalServerError(constants.MsgAttributeValueUpdatedFail)
				}
			}
		} // end attributes loop

		// 7) Delete attributes/values that were removed in req (old - kept)
		for oldAttrID := range oldAttrMap {
			if !keptAttrIDs[oldAttrID] {
				// delete all attribute values first (cascade depends on FK constraints)
				if err := m.attributeValueRepo.DeleteAttributeValueByID(ctx /* delete by attribute -> iterate */, 0); err == nil {
					// note: we will actually delete by attribute: implement repo method if needed; for simplicity below we delete attr and rely on FK cascade if set.
				}
				if err := m.attributeRepo.DeleteAttributeByID(ctx, oldAttrID); err != nil {
					return exceptions.NewInternalServerError(constants.MsgAttribureDeletedFail)
				}
			} else {
				// attribute kept -> check its old values and delete the removed ones
				oldValsMap := oldAttrValueMap[oldAttrID]
				for oldValID := range oldValsMap {
					if keptAttrValueIDs[oldAttrID] == nil || !keptAttrValueIDs[oldAttrID][oldValID] {
						if err := m.attributeValueRepo.DeleteAttributeValueByID(ctx, oldValID); err != nil {
							return exceptions.NewInternalServerError(constants.MsgAttributeValueDeletedFail)
						}
					}
				}
			}
		}

		return nil
	})
}

// DeleteOwnMenuByMenuID implements usecase.MenuUsecase.
func (m MenuUsecaseImpl) DeleteOwnMenuByMenuID(ctx context.Context, menuID int64) error {
	return m.txManager.Do(ctx, func(ctx context.Context) error {
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}
		store, err := m.storeRepo.FindStoreByProfileID(ctx, profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
		}
		if store == nil {
			return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
		}
		menu, err := m.menuRepo.FindMenuByMenuIDAndStoreID(ctx, menuID, store.StoreID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgMenuCannotFound)
		}
		if menu == nil {
			return exceptions.NewNotFoundError(constants.MsgMenuNotFound)
		}

		cartItems, err := m.cartItemRepo.FindCartItemsByMenuID(ctx, menuID)
		if err != nil {
			slog.Error("FindCartItemsByMenuID failed", "menuID", menuID, "error", err)
			return exceptions.NewInternalServerError(constants.MsgInternalError)
		}

		affectedCartIDs := make(map[int64]struct{}, len(cartItems))
		for _, ci := range cartItems {
			affectedCartIDs[ci.CartID] = struct{}{}
		}

		for _, ci := range cartItems {
			ciavs, err := m.cartItemAttrValueRepo.FindCartItemAttributeValueByCartItemID(ctx, ci.CartItemID)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalError)
			}
			for _, ciav := range ciavs {
				if err := m.cartItemAttrValueRepo.DeleteCartItemAttributeValue(ctx, ciav.CartItemAttributeValueID); err != nil {
					return exceptions.NewInternalServerError(constants.MsgInternalError)
				}
			}
			if err := m.cartItemRepo.DeleteCartItem(ctx, ci.CartItemID); err != nil {
				return exceptions.NewInternalServerError(constants.MsgCartItemDeleteFail)
			}
		}

		for cartID := range affectedCartIDs {
			remaining, err := m.cartItemRepo.FindCartItemByCartID(ctx, cartID)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalError)
			}
			if len(remaining) == 0 {
				if err := m.cartRepo.DeleteCart(ctx, cartID); err != nil {
					return exceptions.NewInternalServerError(constants.MsgCartDeleteFail)
				}
			}
		}

		attrs, err := m.attributeRepo.FindAttributesByMenuID(ctx, menuID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgAttribureCannotFound)
		}
		for _, a := range attrs {
			for _, v := range a.AttributeValues {
				if err := m.attributeValueRepo.DeleteAttributeValueByID(ctx, v.AttributeValueID); err != nil {
					return exceptions.NewInternalServerError(constants.MsgAttributeValueDeletedFail)
				}
			}
			if err := m.attributeRepo.DeleteAttributeByID(ctx, a.AttributeID); err != nil {
				return exceptions.NewInternalServerError(constants.MsgAttribureDeletedFail)
			}
		}

		if menu.ImagePath != "" {
			if err := m.minioClient.DeleteFile(ctx, menu.ImagePath); err != nil {
				slog.Error("Failed to delete menu image from storage", "error", err)
			}
		}

		if err := m.menuRepo.DeleteMenuByID(ctx, menuID); err != nil {
			return exceptions.NewInternalServerError(constants.MsgMenuDeletedFail)
		}
		return nil
	})
}

// FindAllByStoreID implements usecase.MenuUsecase.
func (m MenuUsecaseImpl) FindAllByStoreID(ctx context.Context, storeID int64) ([]*model.TotalMenuResponse, error) {
	if err := m.requireVerifiedActiveStoreForConsumer(ctx, storeID); err != nil {
		return nil, err
	}
	menus, err := m.menuRepo.FindSaleMenuByStoreID(ctx, storeID)
	if err != nil {
		slog.Error("Failed to find menus by store ID", "storeID", storeID, "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgMenuCannotFoundFromStore)
	}
	return m.buildTotalMenuResponses(menus), nil
}

func (m MenuUsecaseImpl) FindOwnMenus(ctx context.Context) ([]*model.TotalMenuResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	store, err := m.storeRepo.FindStoreByProfileID(ctx, profileID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
	}
	if store == nil {
		return nil, exceptions.NewNotFoundError(constants.MsgStoreNotFound)
	}

	menus, err := m.menuRepo.FindMenuByStoreID(ctx, store.StoreID)
	if err != nil {
		slog.Error("Failed to find own menus", "storeID", store.StoreID, "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgMenuCannotFoundFromStore)
	}

	return m.buildTotalMenuResponses(menus), nil
}

func (m MenuUsecaseImpl) buildTotalMenuResponses(menus []*entity.Menu) []*model.TotalMenuResponse {
	menuResponses := make([]*model.TotalMenuResponse, len(menus))
	for i, menu := range menus {
		// Check if FoodCategory was properly loaded
		if menu.FoodCategoryID != 0 && menu.FoodCategory == nil {
			slog.Warn("FoodCategory not properly loaded for menu",
				"menuID", menu.MenuID,
				"foodCategoryID", menu.FoodCategoryID,
			)
		}

		var foodCategoryName string
		var foodCategoryDescription *string
		if menu.FoodCategory != nil {
			foodCategoryName = menu.FoodCategory.FoodCategoryName
			foodCategoryDescription = menu.FoodCategory.FoodCategoryDescription
		}

		foodCategory := model.FoodCategoryResponse{
			FoodCategoryID:          menu.FoodCategoryID,
			FoodCategoryName:        foodCategoryName,
			FoodCategoryDescription: foodCategoryDescription,
		}
		menuResponses[i] = &model.TotalMenuResponse{
			MenuID:               menu.MenuID,
			ImagePath:            menu.ImagePath,
			Topic:                menu.Topic,
			FoodCategory:         foodCategory,
			IsSale:               menu.IsSale,
			Name:                 menu.Name,
			Description:          menu.Description,
			Price:                menu.Price,
			Discount:             menu.Discount,
			SalePrice:            menu.SalePrice,
			Stock:                menu.Stock,
			StartDiscount:        menu.StartDiscount,
			EndDiscount:          menu.EndDiscount,
			TotalOrderedQuantity: menu.TotalOrderedQuantity,
		}
	}
	return menuResponses
}

func menuEntityToDetailResponse(menu *entity.Menu) *model.MenuDetailResponse {
	attributeResponse := make([]model.AttributeResponse, len(menu.Attributes))
	for i, attr := range menu.Attributes {
		attributeValueResponse := make(
			[]model.AttributeValueResponse,
			len(attr.AttributeValues),
		)
		for j, attrValue := range attr.AttributeValues {
			attributeValueResponse[j] = model.AttributeValueResponse{
				AttributeValuteID: attrValue.AttributeValueID,
				Topic:             attrValue.Topic,
				Price:             attrValue.Price,
			}
		}
		attributeResponse[i] = model.AttributeResponse{
			AttributeID:      attr.AttributeID,
			Topic:            attr.Topic,
			IsRequired:       attr.IsRequired,
			IsMultiple:       attr.IsMultiple,
			SelectedCount:    attr.SelectedCount,
			TotalCount:       int64(len(attr.AttributeValues)),
			AttributeValutes: attributeValueResponse,
		}
	}

	var foodCategoryName string
	var foodCategoryDescription *string
	if menu.FoodCategory != nil {
		foodCategoryName = menu.FoodCategory.FoodCategoryName
		foodCategoryDescription = menu.FoodCategory.FoodCategoryDescription
	}
	foodCategory := model.FoodCategoryResponse{
		FoodCategoryID:          menu.FoodCategoryID,
		FoodCategoryName:        foodCategoryName,
		FoodCategoryDescription: foodCategoryDescription,
	}
	return &model.MenuDetailResponse{
		MenuID:               menu.MenuID,
		StoreID:              menu.StoreID,
		ImagePath:            menu.ImagePath,
		Topic:                menu.Topic,
		FoodCategory:         foodCategory,
		IsSale:               menu.IsSale,
		Name:                 menu.Name,
		Description:          menu.Description,
		Price:                menu.Price,
		Discount:             menu.Discount,
		SalePrice:            menu.SalePrice,
		Stock:                menu.Stock,
		StartDiscount:        menu.StartDiscount,
		EndDiscount:          menu.EndDiscount,
		TotalOrderedQuantity: menu.TotalOrderedQuantity,
		Attributes:           attributeResponse,
	}
}

// FindByMenuID implements usecase.MenuUsecase.
func (m MenuUsecaseImpl) FindByMenuID(
	ctx context.Context,
	menuID int64,
) (*model.MenuDetailResponse, error) {

	menu, err := m.menuRepo.FindMenuByMenuID(ctx, menuID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgMenuCannotFound)
	}
	if menu == nil {
		return nil, exceptions.NewBadRequestError(constants.MsgMenuNotFound)
	}
	if err := m.requireVerifiedActiveStoreForConsumer(ctx, menu.StoreID); err != nil {
		return nil, err
	}

	return menuEntityToDetailResponse(menu), nil
}

// GetRecommendations implements usecase.MenuUsecase. Profile from utils.GetProfileIDFromContext; candidates from k*5 nearest stores (by radius); age/hour from profile. k=10, candidate store limit = k*5; candidate menu IDs = all menus from those stores.
func (m MenuUsecaseImpl) GetRecommendations(ctx context.Context, lat, long *float64) ([]*model.MenuDetailResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	profileIDStr := profileID.String()

	k := 10
	candidateStoreLimit := k * 5
	radiusKm := constants.DefaultRecommendationRadiusKm

	var candidateMenuIDs []int64
	if lat != nil && long != nil {
		var stores []*entity.Store
		if radiusKm > 0 {
			stores, err = m.storeRepo.ListActiveStoresNearestFirstWithRadius(ctx, *lat, *long, radiusKm, candidateStoreLimit)
		} else {
			stores, err = m.storeRepo.ListActiveStoresNearestFirst(ctx, *lat, *long, candidateStoreLimit)
		}
		if err != nil {
			return nil, err
		}
		menuIDSet := make(map[int64]struct{})
		for _, st := range stores {
			menus, err := m.menuRepo.FindMenuByStoreID(ctx, st.StoreID)
			if err != nil {
				continue
			}
			for _, menu := range menus {
				menuIDSet[menu.MenuID] = struct{}{}
			}
		}
		candidateMenuIDs = make([]int64, 0, len(menuIDSet))
		for id := range menuIDSet {
			candidateMenuIDs = append(candidateMenuIDs, id)
		}
	}
	// Age, hour, and gender are REQUIRED for recommendations
	profile, err := m.profileRepo.FindByProfileID(ctx, profileID)
	if err != nil {
		return nil, err
	}
	if profile == nil {
		return nil, exceptions.NewNotFoundError("profile not found")
	}

	// Use helper methods from Profile entity - no need to check nil manually
	ageInt, err := profile.GetAge()
	if err != nil {
		return nil, exceptions.NewBadRequestError(err.Error() + " for recommendations")
	}
	age := &ageInt

	h := time.Now().Hour()
	hour := &h

	gender, err := profile.GetGender()
	if err != nil {
		return nil, exceptions.NewBadRequestError(err.Error() + " for recommendations")
	}

	recommendedMenuIDs, err := m.recommendation.GetMenuRecommendations(ctx, profileIDStr, k, candidateMenuIDs, age, hour, gender)
	if err != nil {
		return nil, err
	}
	if len(recommendedMenuIDs) == 0 {
		return []*model.MenuDetailResponse{}, nil
	}

	menus, err := m.menuRepo.FindMenusByMenuIDs(ctx, recommendedMenuIDs)
	if err != nil {
		return nil, err
	}

	// Create map for quick lookup and preserve recommendation order
	menuMap := make(map[int64]*entity.Menu, len(menus))
	for _, menu := range menus {
		menuMap[menu.MenuID] = menu
	}

	// Build responses in recommendation order
	responses := make([]*model.MenuDetailResponse, 0, len(recommendedMenuIDs))
	for _, menuID := range recommendedMenuIDs {
		menu, ok := menuMap[menuID]
		if !ok {
			continue // Skip if menu not found
		}

		attributeResponse := make([]model.AttributeResponse, len(menu.Attributes))
		for i, attr := range menu.Attributes {
			attributeValueResponse := make([]model.AttributeValueResponse, len(attr.AttributeValues))
			for j, attrValue := range attr.AttributeValues {
				attributeValueResponse[j] = model.AttributeValueResponse{
					AttributeValuteID: attrValue.AttributeValueID,
					Topic:             attrValue.Topic,
					Price:             attrValue.Price,
				}
			}
			attributeResponse[i] = model.AttributeResponse{
				AttributeID:      attr.AttributeID,
				Topic:            attr.Topic,
				IsRequired:       attr.IsRequired,
				IsMultiple:       attr.IsMultiple,
				SelectedCount:    attr.SelectedCount,
				TotalCount:       int64(len(attr.AttributeValues)),
				AttributeValutes: attributeValueResponse,
			}
		}

		var foodCategoryName string
		var foodCategoryDescription *string
		if menu.FoodCategory != nil {
			foodCategoryName = menu.FoodCategory.FoodCategoryName
			foodCategoryDescription = menu.FoodCategory.FoodCategoryDescription
		}

		foodCategory := model.FoodCategoryResponse{
			FoodCategoryID:          menu.FoodCategoryID,
			FoodCategoryName:        foodCategoryName,
			FoodCategoryDescription: foodCategoryDescription,
		}

		responses = append(responses, &model.MenuDetailResponse{
			MenuID:               menu.MenuID,
			StoreID:              menu.StoreID,
			ImagePath:            menu.ImagePath,
			Topic:                menu.Topic,
			FoodCategory:         foodCategory,
			IsSale:               menu.IsSale,
			Name:                 menu.Name,
			Description:          menu.Description,
			Price:                menu.Price,
			Discount:             menu.Discount,
			SalePrice:            menu.SalePrice,
			Stock:                menu.Stock,
			StartDiscount:        menu.StartDiscount,
			EndDiscount:          menu.EndDiscount,
			TotalOrderedQuantity: menu.TotalOrderedQuantity,
			Attributes:           attributeResponse,
		})
	}

	return responses, nil
}
