package usecase

import (
	"context"
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/entity"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/repository"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type CartUsecaseImpl struct {
	cartRepo              repository.CartRepository
	cartItemRepo          repository.CartItemRepository
	cartItemAttrValueRepo repository.CartItemAttributeValueRepository
	menuRepo              repository.MenuRepository
	attributeRepo         repository.AttributeRepository
	attributeValueRepo    repository.AttributeValueRepository
	txManager             service.TransactionService
}

func NewCartUsecaseImpl(cartRepo repository.CartRepository, cartItemRepo repository.CartItemRepository, cartItemAttrValueRepo repository.CartItemAttributeValueRepository, attributeRepo repository.AttributeRepository,
	attributeValueRepo repository.AttributeValueRepository, menuRepo repository.MenuRepository, txManager service.TransactionService) usecase.CartUsecase {
	return &CartUsecaseImpl{cartRepo: cartRepo, cartItemRepo: cartItemRepo, cartItemAttrValueRepo: cartItemAttrValueRepo, menuRepo: menuRepo, attributeRepo: attributeRepo, attributeValueRepo: attributeValueRepo, txManager: txManager}
}

// AddCartItem implements usecase.CartUsecase.
func (c *CartUsecaseImpl) AddCartItem(ctx context.Context, req *model.CartItemCreateRequest) error {
	return c.txManager.Do(ctx, func(ctx context.Context) error {

		// profileID
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		// validate menu
		menu, err := c.menuRepo.FindMenuByMenuID(ctx, req.MenuID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgMenuCannotFound)
		}
		if menu == nil {
			return exceptions.NewNotFoundError(constants.MsgMenuNotFound)
		}

		if req.Quantity <= 0 {
			return exceptions.NewBadRequestError(constants.MsgInvalidOrderItemQty)
		}
		if menu.Stock != nil && req.Quantity > *menu.Stock {
			return exceptions.NewBadRequestError(constants.MsgInvalidOrderItemQty)
		}

		// Load menu attributes to validate required and multiple
		menuAttributes, err := c.attributeRepo.FindAttributesByMenuID(ctx, req.MenuID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgMenuCannotFound)
		}

		// Build map of attributes by ID
		attrMap := make(map[int64]*entity.Attribute)
		for _, attr := range menuAttributes {
			attrMap[attr.AttributeID] = attr
		}

		// Validate attribute values: check required and multiple
		attrValueCountMap := make(map[int64]int) // attributeID -> count of selected values
		for _, reqAttrVal := range req.AttributeValues {
			// Check if attribute belongs to menu
			if _, exists := attrMap[reqAttrVal.AttributeID]; !exists {
				return exceptions.NewBadRequestError("attribute does not belong to this menu")
			}

			// Count selected values per attribute
			attrValueCountMap[reqAttrVal.AttributeID]++

			// Validate attribute value belongs to attribute
			attrValue, err := c.attributeValueRepo.FindAttributeValueByIDAndAttributeID(
				ctx,
				reqAttrVal.AttributeValueID,
				reqAttrVal.AttributeID,
			)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgAttributeValueCannotFound)
			}
			if attrValue == nil {
				return exceptions.NewNotFoundError(constants.MsgAttributeValueNotFound)
			}
		}

		// Validate required attributes and multiple selection
		for attrID, attr := range attrMap {
			selectedCount := attrValueCountMap[attrID]

			// Check if required attribute has at least one value
			if attr.IsRequired && selectedCount == 0 {
				return exceptions.NewBadRequestError("required attribute must have at least one value selected")
			}

			// Check if single selection attribute has more than one value
			if !attr.IsMultiple && selectedCount > 1 {
				return exceptions.NewBadRequestError("attribute only allows single selection")
			}

			// Check if multiple selection exceeds SelectedCount limit
			if attr.IsMultiple && attr.SelectedCount > 0 && selectedCount > int(attr.SelectedCount) {
				return exceptions.NewBadRequestError("attribute selection exceeds maximum allowed count")
			}
		}

		// find cart by profileID and storeID
		cart, err := c.cartRepo.FindCartByProfileIDAndStoreID(ctx, profileID, menu.StoreID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartCannotFound)
		}

		// if not -> create cart for this user with address snapshot
		if cart == nil {
			newCart := &entity.Cart{
				ProfileID:                  profileID,
				StoreID:                    menu.StoreID,
				OrderType:                  req.OrderType,
				PaymentType:                req.PaymentType,
				SnapshotContactName:        req.ContactName,
				SnapshotContactPhoneNumber: req.ContactPhoneNumber,
				SnapshotAddressName:        req.AddressName,
				SnapshotAddressLine1:       req.AddressLine1,
				SnapshotAddressLine2:       req.AddressLine2,
				SnapshotSubDistrict:        req.SubDistrict,
				SnapshotDistrict:           req.District,
				SnapshotProvince:           req.Province,
				SnapshotZipCode:            req.ZipCode,
				SnapshotLatitude:           req.Latitude,
				SnapshotLongitude:          req.Longitude,
				SnapshotNote:               req.Note,
			}
			if err := c.cartRepo.Create(ctx, newCart); err != nil {
				return exceptions.NewInternalServerError(constants.MsgCartCreateFail)
			}
			cart = newCart
		} else if req.PaymentType != cart.PaymentType {
			// Update payment type if different
			cart.PaymentType = req.PaymentType
			if err := c.cartRepo.UpdateCart(ctx, cart); err != nil {
				return exceptions.NewInternalServerError(constants.MsgCartUpdateFail)
			}
		}

		// Try to merge quantity into existing cart item when:
		// - same menu
		// - same attribute value ID set
		// - same additional request
		existingItems, err := c.cartItemRepo.FindCartItemByCartID(ctx, cart.CartID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartItemCannotFound)
		}

		requestedAttrValueSet := make(map[int64]bool, len(req.AttributeValues))
		for _, requestedAttrValue := range req.AttributeValues {
			requestedAttrValueSet[requestedAttrValue.AttributeValueID] = true
		}

		for _, existingItem := range existingItems {
			if existingItem.MenuID != req.MenuID {
				continue
			}

			existingAttrValueSet := make(map[int64]bool, len(existingItem.CartItemAttributeValues))
			for _, existingAttrValue := range existingItem.CartItemAttributeValues {
				existingAttrValueSet[existingAttrValue.AttributeValueID] = true
			}

			if !c.compareAttributeValueSets(existingAttrValueSet, requestedAttrValueSet) {
				continue
			}
			if !c.compareAdditionalRequest(existingItem.AdditionalRequest, req.AdditionalRequest) {
				continue
			}

			existingItem.Quantity += req.Quantity
			if err := c.cartItemRepo.UpdateCartItem(ctx, existingItem); err != nil {
				return exceptions.NewInternalServerError(constants.MsgCartItemUpdateFail)
			}

			return nil
		}

		// No matching row found, create a new cart item.
		cartItem := &entity.CartItem{
			CartID:            cart.CartID,
			MenuID:            req.MenuID,
			Quantity:          req.Quantity,
			AdditionalRequest: req.AdditionalRequest,
		}

		if err := c.cartItemRepo.CreateCartItem(ctx, cartItem); err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartItemAddFail)
		}

		if cartItem.CartItemID == 0 {
			return exceptions.NewInternalServerError("cartItemID not created")
		}

		// attribute values - create all attribute values (all are active when creating)
		for _, attr := range req.AttributeValues {
			cav := &entity.CartItemAttributeValue{
				CartItemID:       cartItem.CartItemID,
				AttributeValueID: attr.AttributeValueID,
				IsActive:         true,
			}

			if err := c.cartItemAttrValueRepo.CreateCartItemAttributeValue(ctx, cav); err != nil {
				return exceptions.NewInternalServerError(constants.MsgAttributeValueCreatedFail)
			}
		}

		return nil
	})
}

// CreateOwnCart implements usecase.CartUsecase.
func (c *CartUsecaseImpl) CreateOwnCart(ctx context.Context) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	cart := &entity.Cart{
		ProfileID: profileID,
	}
	if err := c.cartRepo.Create(ctx, cart); err != nil {
		return exceptions.NewInternalServerError(constants.MsgCartCreateFail)
	}
	return nil
}

func (c *CartUsecaseImpl) UpdateCartItemFromCartItemID(ctx context.Context, req *model.CartItemUpsertRequest) error {
	return c.txManager.Do(ctx, func(ctx context.Context) error {

		// 1) ProfileID
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		// 2) Validate menu
		menu, err := c.menuRepo.FindMenuByMenuID(ctx, req.MenuID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgMenuCannotFound)
		}
		if menu == nil {
			return exceptions.NewNotFoundError(constants.MsgMenuNotFound)
		}

		if req.Quantity <= 0 {
			return exceptions.NewBadRequestError(constants.MsgInvalidOrderItemQty)
		}
		if menu.Stock != nil && req.Quantity > *menu.Stock {
			return exceptions.NewBadRequestError(constants.MsgInvalidOrderItemQty)
		}

		// =========================================================
		// CASE 1: CREATE - if CartItemID == nil
		// =========================================================
		if req.CartItemID == nil {
			// find cart by profileID and storeID
			cart, err := c.cartRepo.FindCartByProfileIDAndStoreID(ctx, profileID, menu.StoreID)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgCartCannotFound)
			}
			if cart == nil {
				return exceptions.NewNotFoundError("cart not found for this store. Please add item using AddCartItem first")
			}

			newCartItem := &entity.CartItem{
				CartID:   cart.CartID,
				MenuID:   req.MenuID,
				Quantity: req.Quantity,
			}

			if err := c.cartItemRepo.CreateCartItem(ctx, newCartItem); err != nil {
				return exceptions.NewInternalServerError(constants.MsgCartItemAddFail)
			}

			// create attributeValues
			for _, attr := range req.AttributeValues {
				// validate attributeValue
				attrValue, err := c.attributeValueRepo.FindAttributeValueByID(ctx, attr.AttributeValueID)
				if err != nil {
					return exceptions.NewInternalServerError(constants.MsgAttributeValueCannotFound)
				}
				if attrValue == nil {
					return exceptions.NewNotFoundError(constants.MsgAttributeValueNotFound)
				}

				cav := &entity.CartItemAttributeValue{
					CartItemID:       newCartItem.CartItemID,
					AttributeValueID: attr.AttributeValueID,
					IsActive:         true,
				}

				if err := c.cartItemAttrValueRepo.CreateCartItemAttributeValue(ctx, cav); err != nil {
					return exceptions.NewInternalServerError(constants.MsgAttributeValueCreatedFail)
				}
			}

			return nil
		}

		// =========================================================
		// CASE 2: UPDATE existing cart item
		// =========================================================

		cartItemID := *req.CartItemID

		cartItem, err := c.cartItemRepo.FindCartItemByID(ctx, cartItemID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartItemCannotFound)
		}
		if cartItem == nil {
			return exceptions.NewNotFoundError(constants.MsgCartItemNotFound)
		}

		// validate ownership - check if cart item belongs to user's cart
		cart, err := c.cartRepo.FindCartByCartID(ctx, cartItem.CartID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartCannotFound)
		}
		if cart == nil {
			return exceptions.NewNotFoundError(constants.MsgCartNotFound)
		}
		if cart.ProfileID != profileID {
			return exceptions.NewBadRequestError("cart item does not belong to your cart")
		}

		// validate menu belongs to same store as cart
		if menu.StoreID != cart.StoreID {
			return exceptions.NewBadRequestError("menu does not belong to the same store as cart")
		}

		// update cartItem fields
		cartItem.Quantity = req.Quantity
		cartItem.MenuID = req.MenuID

		if err := c.cartItemRepo.UpdateCartItem(ctx, cartItem); err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartItemUpdateFail)
		}

		// Load old attribute values
		oldValues, err := c.cartItemAttrValueRepo.FindCartItemAttributeValueByCartItemID(ctx, cartItemID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgAttributeValueCannotFound)
		}

		// Delete all old attribute values
		for _, oldValue := range oldValues {
			if err := c.cartItemAttrValueRepo.DeleteCartItemAttributeValue(ctx, oldValue.CartItemAttributeValueID); err != nil {
				return exceptions.NewInternalServerError(constants.MsgAttributeValueDeletedFail)
			}
		}

		// Validate and create new attribute values
		for _, attr := range req.AttributeValues {
			// validate attributeValue
			attrValue, err := c.attributeValueRepo.FindAttributeValueByID(ctx, attr.AttributeValueID)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgAttributeValueCannotFound)
			}
			if attrValue == nil {
				return exceptions.NewNotFoundError(constants.MsgAttributeValueNotFound)
			}

			// create new attribute value
			newAV := &entity.CartItemAttributeValue{
				CartItemID:       cartItemID,
				AttributeValueID: attr.AttributeValueID,
				IsActive:         true,
			}
			if err := c.cartItemAttrValueRepo.CreateCartItemAttributeValue(ctx, newAV); err != nil {
				return exceptions.NewInternalServerError(constants.MsgAttributeValueCreatedFail)
			}
		}

		return nil
	})
}

// FindCartsByProfileID implements usecase.CartUsecase.
func (c *CartUsecaseImpl) FindCartsByProfileID(ctx context.Context) ([]*model.CartResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	carts, err := c.cartRepo.FindCartsByProfileID(ctx, profileID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgCartCannotFound)
	}
	if len(carts) == 0 {
		return []*model.CartResponse{}, nil
	}

	// convert carts to response
	cartResponses := make([]*model.CartResponse, 0, len(carts))
	for _, cart := range carts {
		cartResponses = append(cartResponses, c.convertCartToResponse(ctx, cart))
	}

	return cartResponses, nil
}

// compareAttributeValueSets compares two sets of attribute value IDs
// Returns true if both sets contain the same attribute value IDs
func (c *CartUsecaseImpl) compareAttributeValueSets(set1, set2 map[int64]bool) bool {
	if len(set1) != len(set2) {
		return false
	}

	for id := range set1 {
		if !set2[id] {
			return false
		}
	}

	return true
}

// compareAdditionalRequest compares two AdditionalRequest strings
// Returns true if both are nil or both have the same value
func (c *CartUsecaseImpl) compareAdditionalRequest(req1, req2 *string) bool {
	if req1 == nil && req2 == nil {
		return true
	}
	if req1 == nil || req2 == nil {
		return false
	}
	return *req1 == *req2
}

// isStoreOpen checks if the store is currently open based on OpenTime
func (c *CartUsecaseImpl) isStoreOpen(openTimes []entity.OpenTime) bool {
	now := time.Now()
	currentDayOfWeek := int64(now.Weekday())
	// Convert Sunday (0) to 7, Monday (1) to 1, etc.
	if currentDayOfWeek == 0 {
		currentDayOfWeek = 7
	}
	currentTime := now.Format("15:04:05")

	// Find OpenTime for current day
	for _, openTime := range openTimes {
		isCurrentDay := openTime.DayOfWeek == currentDayOfWeek
		isLegacySunday := currentDayOfWeek == 7 && openTime.DayOfWeek == 0
		if isCurrentDay || isLegacySunday {
			// Check if Open and Close times are set
			if openTime.Open == nil || openTime.Close == nil {
				return false
			}

			// Convert time.Time to string for comparison
			openTimeStr := openTime.Open.Format("15:04:05")
			closeTimeStr := openTime.Close.Format("15:04:05")

			// Check if current time is between open and close time
			return currentTime >= openTimeStr && currentTime <= closeTimeStr
		}
	}

	// If no OpenTime found for current day, store is closed
	return false
}

// convertCartToResponse converts cart entity to CartResponse model
func (c *CartUsecaseImpl) convertCartToResponse(ctx context.Context, cart *entity.Cart) *model.CartResponse {
	// map cart items
	cartItems := make([]model.CartItemResponse, 0, len(cart.Items))
	for _, item := range cart.Items {
		// map attribute values
		attrValues := make([]model.CartItemAttributeValueResponse, 0)
		for _, av := range item.CartItemAttributeValues {
			attrValues = append(attrValues, model.CartItemAttributeValueResponse{
				CartItemAttributeValueID: av.CartItemAttributeValueID,
				AttributeValueID:         av.AttributeValueID,
				AttributeValueTopic:      av.AttributeValue.Topic,
				AttributeValuePrice:      av.AttributeValue.Price,
				IsActive:                 av.IsActive,
			})
		}

		// Get menu name and price - load menu if not preloaded
		menuName := ""
		menuPrice := 0.0
		if item.Menu.MenuID != 0 {
			menuName = item.Menu.Name
			menuPrice = item.Menu.SalePrice
		} else {
			// Menu not preloaded, load it
			menu, err := c.menuRepo.FindMenuByMenuID(ctx, item.MenuID)
			if err == nil && menu != nil {
				menuName = menu.Name
				menuPrice = menu.SalePrice
			}
		}

		cartItem := model.CartItemResponse{
			CartItemID:              item.CartItemID,
			MenuID:                  item.MenuID,
			MenuName:                menuName,
			MenuPrice:               menuPrice,
			Quantity:                item.Quantity,
			CartItemAttributeValues: attrValues,
			AdditionalRequest:       item.AdditionalRequest,
		}
		cartItems = append(cartItems, cartItem)
	}

	// Check if store is currently open
	isOpen := c.isStoreOpen(cart.Store.OpenTime)

	var transportPrice float64
	if cart.OrderType == types.TransportTypeDelivery {
		distanceKm := utils.CalculateDistance(
			cart.Store.Latitude, cart.Store.Longitude,
			cart.SnapshotLatitude, cart.SnapshotLongitude,
		)
		transportPrice = utils.CalculateDeliveryPrice(distanceKm)
	}

	return &model.CartResponse{
		CartID:                     cart.CartID,
		StoreID:                    cart.Store.StoreID,
		StoreName:                  cart.Store.StoreName,
		StoreType:                  cart.Store.StoreType,
		StoreImageUrl:              cart.Store.StoreImagePath,
		StoreLatitude:              cart.Store.Latitude,
		StoreLongitude:             cart.Store.Longitude,
		StoreAddress:               cart.Store.Address,
		OrderType:                  cart.OrderType,
		PaymentType:                cart.PaymentType,
		IsOpen:                     isOpen,
		TransportPrice:             transportPrice,
		CartItems:                  cartItems,
		SnapshotContactName:        cart.SnapshotContactName,
		SnapshotContactPhoneNumber: cart.SnapshotContactPhoneNumber,
		SnapshotAddressName:        cart.SnapshotAddressName,
		SnapshotAddressLine1:       cart.SnapshotAddressLine1,
		SnapshotAddressLine2:       cart.SnapshotAddressLine2,
		SnapshotSubDistrict:        cart.SnapshotSubDistrict,
		SnapshotDistrict:           cart.SnapshotDistrict,
		SnapshotProvince:           cart.SnapshotProvince,
		SnapshotZipCode:            cart.SnapshotZipCode,
		SnapshotLatitude:           cart.SnapshotLatitude,
		SnapshotLongitude:          cart.SnapshotLongitude,
		SnapshotNote:               cart.SnapshotNote,
	}
}

// UpdateCart implements usecase.CartUsecase.
func (c *CartUsecaseImpl) UpdateCart(ctx context.Context, cartID int64, req *model.CartUpdateRequest) error {
	return c.txManager.Do(ctx, func(ctx context.Context) error {
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		// Load cart with items
		cart, err := c.cartRepo.FindCartByCartID(ctx, cartID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartCannotFound)
		}
		if cart == nil {
			return exceptions.NewNotFoundError(constants.MsgCartNotFound)
		}

		// Validate ownership
		if cart.ProfileID != profileID {
			return exceptions.NewForbiddenError("cart does not belong to you")
		}

		// Check if cart has items
		if len(cart.Items) == 0 {
			// Delete cart if no items
			if err := c.cartRepo.DeleteCart(ctx, cartID); err != nil {
				return exceptions.NewInternalServerError(constants.MsgCartDeleteFail)
			}
			return nil
		}

		// Partial update fields
		if req.OrderType != nil {
			// Validate order_type change
			if *req.OrderType == types.TransportTypeDelivery && cart.OrderType == types.TransportTypePickup {
				// Changing from pickup to delivery: must have address
				// Check if address is provided in request OR already exists in cart
				hasAddressInRequest := req.ContactName != nil && req.ContactPhoneNumber != nil && req.AddressLine1 != nil &&
					req.SubDistrict != nil && req.District != nil && req.Province != nil &&
					req.ZipCode != nil && req.Latitude != nil && req.Longitude != nil

				hasAddressInCart := cart.SnapshotContactName != "" && cart.SnapshotContactPhoneNumber != "" && cart.SnapshotAddressLine1 != "" &&
					cart.SnapshotSubDistrict != "" && cart.SnapshotDistrict != "" && cart.SnapshotProvince != "" &&
					cart.SnapshotZipCode != "" && cart.SnapshotLatitude != 0 && cart.SnapshotLongitude != 0

				if !hasAddressInRequest && !hasAddressInCart {
					return exceptions.NewBadRequestError("address fields are required when changing to delivery")
				}
			}
			cart.OrderType = *req.OrderType
		}

		// Update payment type if provided
		if req.PaymentType != nil {
			cart.PaymentType = *req.PaymentType
		}

		// Update address fields if provided
		if req.ContactName != nil {
			cart.SnapshotContactName = *req.ContactName
		}
		if req.ContactPhoneNumber != nil {
			cart.SnapshotContactPhoneNumber = *req.ContactPhoneNumber
		}
		if req.AddressName != nil {
			cart.SnapshotAddressName = *req.AddressName
		}
		if req.AddressLine1 != nil {
			cart.SnapshotAddressLine1 = *req.AddressLine1
		}
		if req.AddressLine2 != nil {
			cart.SnapshotAddressLine2 = req.AddressLine2
		}
		if req.SubDistrict != nil {
			cart.SnapshotSubDistrict = *req.SubDistrict
		}
		if req.District != nil {
			cart.SnapshotDistrict = *req.District
		}
		if req.Province != nil {
			cart.SnapshotProvince = *req.Province
		}
		if req.ZipCode != nil {
			cart.SnapshotZipCode = *req.ZipCode
		}
		if req.Latitude != nil {
			cart.SnapshotLatitude = *req.Latitude
		}
		if req.Longitude != nil {
			cart.SnapshotLongitude = *req.Longitude
		}
		if req.Note != nil {
			cart.SnapshotNote = req.Note
		}

		// Save cart
		if err := c.cartRepo.UpdateCart(ctx, cart); err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartUpdateFail)
		}

		return nil
	})
}

// DeleteCart implements usecase.CartUsecase.
func (c *CartUsecaseImpl) DeleteCart(ctx context.Context, cartID int64) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	// Load cart to validate ownership
	cart, err := c.cartRepo.FindCartByCartID(ctx, cartID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgCartCannotFound)
	}
	if cart == nil {
		return exceptions.NewNotFoundError(constants.MsgCartNotFound)
	}

	// Validate ownership
	if cart.ProfileID != profileID {
		return exceptions.NewForbiddenError("cart does not belong to you")
	}

	// Delete cart (GORM will cascade delete items)
	if err := c.cartRepo.DeleteCart(ctx, cartID); err != nil {
		return exceptions.NewInternalServerError(constants.MsgCartDeleteFail)
	}

	return nil
}

// FindCartByID implements usecase.CartUsecase.
func (c *CartUsecaseImpl) FindCartByID(ctx context.Context, cartID int64) (*model.CartResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	// Load cart with all relationships (including Store.OpenTime)
	cart, err := c.cartRepo.FindCartByCartID(ctx, cartID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgCartCannotFound)
	}
	if cart == nil {
		return nil, exceptions.NewNotFoundError(constants.MsgCartNotFound)
	}

	// Validate ownership
	if cart.ProfileID != profileID {
		return nil, exceptions.NewForbiddenError("cart does not belong to you")
	}

	return c.convertCartToResponse(ctx, cart), nil
}

// UpdateCartItem implements usecase.CartUsecase.
func (c *CartUsecaseImpl) UpdateCartItem(ctx context.Context, cartItemID int64, req *model.CartItemUpdateRequest) error {
	return c.txManager.Do(ctx, func(ctx context.Context) error {
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		// Load cart item with cart
		cartItem, err := c.cartItemRepo.FindCartItemByID(ctx, cartItemID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartItemCannotFound)
		}
		if cartItem == nil {
			return exceptions.NewNotFoundError(constants.MsgCartItemNotFound)
		}

		// Load cart to validate ownership
		cart, err := c.cartRepo.FindCartByCartID(ctx, cartItem.CartID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartCannotFound)
		}
		if cart == nil {
			return exceptions.NewNotFoundError(constants.MsgCartNotFound)
		}

		// Validate ownership
		if cart.ProfileID != profileID {
			return exceptions.NewForbiddenError("cart item does not belong to you")
		}

		// Validate menu
		menu, err := c.menuRepo.FindMenuByMenuID(ctx, cartItem.MenuID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgMenuCannotFound)
		}
		if menu == nil {
			return exceptions.NewNotFoundError(constants.MsgMenuNotFound)
		}

		// Validate menu belongs to same store as cart
		if menu.StoreID != cart.StoreID {
			return exceptions.NewBadRequestError("menu does not belong to the same store as cart")
		}

		// Validate quantity
		if req.Quantity <= 0 {
			return exceptions.NewBadRequestError(constants.MsgInvalidOrderItemQty)
		}
		if menu.Stock != nil && req.Quantity > *menu.Stock {
			return exceptions.NewBadRequestError(constants.MsgInvalidOrderItemQty)
		}

		// Update cart item fields
		cartItem.Quantity = req.Quantity
		cartItem.AdditionalRequest = req.AdditionalRequest

		if err := c.cartItemRepo.UpdateCartItem(ctx, cartItem); err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartItemUpdateFail)
		}

		// Load old attribute values
		oldValues, err := c.cartItemAttrValueRepo.FindCartItemAttributeValueByCartItemID(ctx, cartItemID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgAttributeValueCannotFound)
		}

		// Delete all old attribute values
		for _, oldValue := range oldValues {
			if err := c.cartItemAttrValueRepo.DeleteCartItemAttributeValue(ctx, oldValue.CartItemAttributeValueID); err != nil {
				return exceptions.NewInternalServerError(constants.MsgAttributeValueDeletedFail)
			}
		}

		// Validate and create new attribute values
		for _, attr := range req.AttributeValues {
			// Validate attributeValue
			attrValue, err := c.attributeValueRepo.FindAttributeValueByID(ctx, attr.AttributeValueID)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgAttributeValueCannotFound)
			}
			if attrValue == nil {
				return exceptions.NewNotFoundError(constants.MsgAttributeValueNotFound)
			}

			// Create new attribute value
			newAV := &entity.CartItemAttributeValue{
				CartItemID:       cartItemID,
				AttributeValueID: attr.AttributeValueID,
				IsActive:         true,
			}
			if err := c.cartItemAttrValueRepo.CreateCartItemAttributeValue(ctx, newAV); err != nil {
				return exceptions.NewInternalServerError(constants.MsgAttributeValueCreatedFail)
			}
		}

		return nil
	})
}

// DeleteCartItem implements usecase.CartUsecase.
func (c *CartUsecaseImpl) DeleteCartItem(ctx context.Context, cartItemID int64) error {
	return c.txManager.Do(ctx, func(ctx context.Context) error {
		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		// Load cart item
		cartItem, err := c.cartItemRepo.FindCartItemByID(ctx, cartItemID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartItemCannotFound)
		}
		if cartItem == nil {
			return exceptions.NewNotFoundError(constants.MsgCartItemNotFound)
		}

		// Load cart to validate ownership
		cart, err := c.cartRepo.FindCartByCartID(ctx, cartItem.CartID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartCannotFound)
		}
		if cart == nil {
			return exceptions.NewNotFoundError(constants.MsgCartNotFound)
		}

		// Validate ownership
		if cart.ProfileID != profileID {
			return exceptions.NewForbiddenError("cart item does not belong to you")
		}

		// Delete cart item
		if err := c.cartItemRepo.DeleteCartItem(ctx, cartItemID); err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartItemDeleteFail)
		}

		// Check if cart has no items left
		items, err := c.cartItemRepo.FindCartItemByCartID(ctx, cart.CartID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartItemCannotFound)
		}

		if len(items) == 0 {
			// Delete cart if no items left
			if err := c.cartRepo.DeleteCart(ctx, cart.CartID); err != nil {
				return exceptions.NewInternalServerError(constants.MsgCartDeleteFail)
			}
		}

		return nil
	})
}
