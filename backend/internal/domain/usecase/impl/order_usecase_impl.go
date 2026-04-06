package usecase

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"slices"
	"sort"
	"strings"
	"sync"
	"time"
	"unicode/utf8"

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
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type OrderUsecaseImpl struct {
	orderRepo         repository.OrderRepository
	orderItemRepo     repository.OrderItemRepository
	storeRepo         repository.StoreRepository
	riderRepo         repository.RiderRepository
	menuRepo          repository.MenuRepository
	profileRepo       repository.ProfileRepository
	cartRepo          repository.CartRepository
	cartItemRepo      repository.CartItemRepository
	riderReviewRepo   repository.RiderReviewRepository
	txManager         service.TransactionService
	wsService         service.WebSocketService // Optional: for sending WebSocket notifications
	notificationUC    usecase.NotificationUsecase
	behaviorScoreUC   usecase.BehaviorScoreUsecase
	orderJobOfferRepo repository.OrderJobOfferRepository

	// editing
	storeReviewRepo repository.StoreReviewRepository

	// Pending job offers: orderID -> offer; cleared on accept or timeout (timer + findingStartedAt from memory; offered riders from DB)
	pendingOfferMu sync.Mutex
	pendingOffers  map[int64]*pendingOffer

	// Pending accept timeout: store must accept within 10 min or order is canceled
	pendingAcceptMu     sync.Mutex
	pendingAcceptTimers map[int64]*time.Timer
}

type pendingOffer struct {
	profileIDs         []uuid.UUID
	excludedProfileIDs map[uuid.UUID]struct{} // all profile IDs we've offered so far (for next round)
	findingStartedAt   time.Time              // when finding started; after 10 min we cancel
	timer              *time.Timer
}

func NewOrderRepositoryImpl(
	orderRepo repository.OrderRepository,
	orderItemRepo repository.OrderItemRepository,
	storeRepo repository.StoreRepository,
	riderRepo repository.RiderRepository,
	menuRepo repository.MenuRepository,
	profileRepo repository.ProfileRepository,
	cartRepo repository.CartRepository,
	cartItemRepo repository.CartItemRepository,
	riderReviewRepo repository.RiderReviewRepository,
	txManager service.TransactionService,
	wsService service.WebSocketService,
	notificationUC usecase.NotificationUsecase,
	behaviorScoreUC usecase.BehaviorScoreUsecase,
	orderJobOfferRepo repository.OrderJobOfferRepository,
	//editing
	storeReviewRepo repository.StoreReviewRepository,
) usecase.OrderUsecase {
	return &OrderUsecaseImpl{
		orderRepo:         orderRepo,
		orderItemRepo:     orderItemRepo,
		storeRepo:         storeRepo,
		riderRepo:         riderRepo,
		menuRepo:          menuRepo,
		profileRepo:       profileRepo,
		cartRepo:          cartRepo,
		cartItemRepo:      cartItemRepo,
		riderReviewRepo:   riderReviewRepo,
		txManager:         txManager,
		wsService:         wsService,
		notificationUC:    notificationUC,
		behaviorScoreUC:   behaviorScoreUC,
		orderJobOfferRepo: orderJobOfferRepo,
		//editing
		storeReviewRepo:     storeReviewRepo,
		pendingOffers:       make(map[int64]*pendingOffer),
		pendingAcceptTimers: make(map[int64]*time.Timer),
	}
}

func (o *OrderUsecaseImpl) CreateOrder(ctx context.Context, req *model.OrderCreateRequest) (*model.OrderHistoryDetailReponse, error) {
	var createdOrderID int64
	var createdProfileID uuid.UUID
	var createdStoreID int64

	if err := o.txManager.Do(ctx, func(ctx context.Context) error {

		profileID, err := utils.GetProfileIDFromContext(ctx)
		if err != nil {
			return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}

		profile, err := o.profileRepo.FindByProfileID(ctx, profileID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgProfileCannotFound)
		}
		if profile == nil {
			return exceptions.NewNotFoundError(constants.MsgProfileNotFound)
		}

		// 1. get cart by cartID
		cart, err := o.cartRepo.FindCartByCartID(ctx, req.CartID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartCannotFound)
		}
		if cart == nil {
			return exceptions.NewNotFoundError(constants.MsgCartNotFound)
		}

		// 2. validate ownership - ensure this cart belongs to the profile
		if cart.ProfileID != profileID {
			return exceptions.NewForbiddenError("cart does not belong to you")
		}

		// 3. validate payment type
		if cart.PaymentType == "" {
			return exceptions.NewBadRequestError("payment type is required in cart")
		}

		// 4. validate store
		store, err := o.storeRepo.FindStoreByStoreID(ctx, cart.StoreID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgStoreCannotFound)
		}
		if store == nil {
			return exceptions.NewNotFoundError(constants.MsgStoreNotFound)
		}

		// 4. get cart items by cartID
		items, err := o.cartItemRepo.FindCartItemByCartID(ctx, cart.CartID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgCartItemCannotFound)
		}
		if len(items) == 0 {
			return exceptions.NewBadRequestError(constants.MsgOrderItemEmpty)
		}

		// // 3. validate items
		// if len(req.Items) == 0 {
		// 	return exceptions.NewBadRequestError(constants.MsgOrderItemEmpty)
		// }

		// Q: calculate total transport price
		addressStoreLat, addressStoreLng := store.Latitude, store.Longitude
		addressCustomerLat, addressCustomerLng := cart.SnapshotLatitude, cart.SnapshotLongitude

		distanceKm := utils.CalculateDistance(
			addressStoreLat,
			addressStoreLng,
			addressCustomerLat,
			addressCustomerLng,
		)

		var transportPrice float64
		if cart.OrderType == types.TransportTypeDelivery {
			transportPrice = utils.CalculateDeliveryPrice(distanceKm)
		}
		// else {
		// 	transportPrice = 0
		// }

		// Build address string from cart snapshot
		snapshotAddress := cart.SnapshotAddressLine1
		if cart.SnapshotAddressLine2 != nil && *cart.SnapshotAddressLine2 != "" {
			snapshotAddress += ", " + *cart.SnapshotAddressLine2
		}
		snapshotAddress += ", " + cart.SnapshotSubDistrict + ", " + cart.SnapshotDistrict + ", " + cart.SnapshotProvince + " " + cart.SnapshotZipCode

		// 5. create order (total = 0 first)
		order := &entity.Order{
			ProfileID:   profileID,
			StoreID:     cart.StoreID,
			OrderType:   cart.OrderType,
			TotalPrice:  0,
			Status:      types.OrderStatusTypePending,
			PaymentType: cart.PaymentType,

			TransportPrice:           &transportPrice,
			SnapshotStoreName:        store.StoreName,
			SnapshotStoreAddress:     store.Address,
			SnapshotStorePhoneNumber: store.PhoneNumber,

			SnapshotCustomerName:        cart.SnapshotContactName,
			SnapshotCustomerPhoneNumber: cart.SnapshotContactPhoneNumber,
			SnapshotCustomerAddress:     snapshotAddress,
			SnapshotCustomerAddressName: cart.SnapshotAddressName,
			SnapshotAddressNote:         cart.SnapshotNote,
			SnapshotCustomerLatitude:    cart.SnapshotLatitude,
			SnapshotCustomerLongitude:   cart.SnapshotLongitude,
		}

		if err := o.orderRepo.CreateOrder(ctx, order); err != nil {
			return exceptions.NewInternalServerError(constants.MsgOrderCreatedFail)
		}

		if order.OrderID == 0 {
			return exceptions.NewInternalServerError(constants.MsgOrderIDCreatedFail)
		}

		// Store order info for WebSocket/notification
		createdOrderID = order.OrderID
		createdProfileID = profileID
		createdStoreID = cart.StoreID

		// 5. create order items & calculate total
		var totalPrice float64
		var totalQuantity int64

		for _, item := range items {

			menu, err := o.menuRepo.FindMenuByMenuIDAndStoreID(
				ctx,
				item.MenuID,
				cart.StoreID,
			)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalServerError)
			}
			if menu == nil {
				return exceptions.NewNotFoundError(constants.MsgMenuNotFound)
			}

			// quantity validation
			if item.Quantity <= 0 {
				return exceptions.NewBadRequestError(constants.MsgInvalidOrderItemQty)
			}
			if menu.Stock != nil && item.Quantity > *menu.Stock {
				return exceptions.NewBadRequestError(constants.MsgInvalidOrderItemQty)
			}

			// TODO: validate attr value
			// e.g. validateMenuAttributes(menu, item.SnapshotMenuAttrValue)

			totalQuantity += item.Quantity
			priceAtPurchase := menu.SalePrice
			var topics []string
			for _, attrValue := range item.CartItemAttributeValues {
				if attrValue.IsActive {
					topics = append(topics, attrValue.AttributeValue.Topic)
					priceAtPurchase += attrValue.AttributeValue.Price
				}
			}
			snapshot := strings.Join(topics, ", ")

			itemTotal := float64(item.Quantity) * priceAtPurchase
			totalPrice += itemTotal

			orderItem := &entity.OrderItem{
				OrderID:  order.OrderID,
				MenuID:   menu.MenuID,
				Quantity: item.Quantity,

				SnapshotMenuName:      menu.Name,
				SnapshotMenuPrice:     menu.SalePrice,
				SnapshotMenuAttrValue: &snapshot,
				PriceAtPurchase:       priceAtPurchase,
				AdditionalRequest:     item.AdditionalRequest,
			}

			if err := o.orderItemRepo.AddOrderItemToOrder(ctx, orderItem); err != nil {
				return exceptions.NewInternalServerError(constants.MsgOrderItemAddedFail)
			}

			// optional: decrease stock
			if menu.Stock != nil {
				newStock := *menu.Stock - item.Quantity
				if err := o.menuRepo.UpdateStock(ctx, menu.MenuID, newStock); err != nil {
					return exceptions.NewInternalServerError(constants.MsgInternalServerError)
				}
			}

			// update totalCount in menu
			if err := o.menuRepo.UpdateTotalOrderedQuantity(ctx, menu.MenuID, item.Quantity); err != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalServerError)
			}
		}

		// check is totalQuantity in order > MAX_QUANTITY_PER_ORDER
		if totalQuantity > constants.MaxQuantityPerOrder {
			return exceptions.NewBadRequestError(constants.MsgTotalQuantityIsInvalid)
		}

		// 6. update total price
		if err := o.orderRepo.UpdateTotalPrice(
			ctx,
			order.OrderID,
			totalPrice,
		); err != nil {
			return exceptions.NewInternalServerError(constants.MsgOrderUpdatedFail)
		}

		return nil
	}); err != nil {
		return nil, err
	}

	// Fetch created order to return as response
	var orderDetail *model.OrderHistoryDetailReponse
	if createdOrderID > 0 {
		o.startPendingAcceptTimer(createdOrderID)
		createdOrder, err := o.orderRepo.FindOrderByID(ctx, createdOrderID)
		if err == nil && createdOrder != nil {
			// Convert to OrderHistoryDetailReponse
			orderDetail = o.convertOrderToDetailResponse(createdOrder)

			// Send WebSocket notification for new order creation
			if o.wsService != nil {
				// Convert to OrderStatusResponse
				statusResponse := o.convertOrderToStatusResponse(createdOrder)

				// Send to customer
				o.wsService.SendToProfile(createdProfileID, constants.EventOrderStatusUpdate, []*model.OrderStatusResponse{statusResponse})

				// Send to store owner
				store, err := o.storeRepo.FindStoreByStoreID(ctx, createdStoreID)
				if err == nil && store != nil {
					o.wsService.SendToProfile(store.ProfileID, constants.EventOrderStatusUpdate, []*model.OrderStatusResponse{statusResponse})
				}

				// Create notifications (customer + store)
				if o.notificationUC != nil {
					route := "/orders/" + fmt.Sprintf("%d", createdOrderID)
					data := map[string]interface{}{
						"order_id": createdOrderID,
						"status":   createdOrder.Status,
					}
					_ = o.notificationUC.CreateNotification(ctx, &model.NotificationCreateInput{
						ProfileID: createdProfileID,
						Role:      constants.RoleUser,
						Type:      constants.NotifTypeOrderStatus,
						Title:     constants.NotifTitleOrderCreated,
						Body:      constants.NotifBodyOrderCreatedUser,
						Route:     route,
						Data:      data,
					})
					if store != nil {
						_ = o.notificationUC.CreateNotification(ctx, &model.NotificationCreateInput{
							ProfileID: store.ProfileID,
							Role:      constants.RoleStore,
							Type:      constants.NotifTypeOrderStatus,
							Title:     constants.NotifTitleOrderCreated,
							Body:      constants.NotifBodyOrderCreatedStore,
							Route:     route,
							Data:      data,
						})
					}
				}
			}
		}
	}

	if orderDetail == nil {
		return nil, exceptions.NewInternalServerError("Failed to retrieve created order")
	}

	return orderDetail, nil
}

func isStatusIn(
	status types.OrderStatusType,
	allowed ...types.OrderStatusType,
) bool {
	for _, s := range allowed {
		if status == s {
			return true
		}
	}
	return false
}

// --- pick up ---
// waiting store accept order (store) -> waiting store cooking (store) -> cooking success (store) -> waiting user pick up (user)-> success

// delivery
// waiting store accept order (store) -> waiting rider accept order (rider) -> waiting store cooking (store) -> waiting rider come to store (rider) -> waiting rider bring to user (rider) -> arrived -> completed (rider) -> success

func (o *OrderUsecaseImpl) UpdateOrderStatus(ctx context.Context, req *model.OrderUpdateStatusRequest) error {

	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	order, err := o.orderRepo.FindOrderByID(ctx, req.OrderID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	if order == nil {
		return exceptions.NewNotFoundError(constants.MsgOrderNotFound)
	}

	codeTrim := normalizeBehaviorEventCode(req.BehaviorEventCode)
	commentOut, err := validateOptionalBehaviorComment(req.Comment)
	if err != nil {
		if errors.Is(err, errBehaviorCommentTooLong) {
			return exceptions.NewBadRequestError(constants.MsgOrderBehaviorCommentTooLong)
		}
		return exceptions.NewBadRequestError(constants.MsgInvalidInput)
	}
	if req.Status != types.OrderStatusTypeCanceled {
		if codeTrim != "" || commentOut != nil {
			return exceptions.NewBadRequestError(constants.MsgOrderBehaviorFieldsOnlyOnCancel)
		}
		if strings.TrimSpace(req.Type) != "" {
			return exceptions.NewBadRequestError(constants.MsgInvalidInput)
		}
	} else if commentOut != nil && codeTrim == "" {
		// Free-text with self-penalty cancel (type store|rider, no behavior_event_code) is allowed.
		t := strings.ToLower(strings.TrimSpace(req.Type))
		if t != constants.RoleStore && t != constants.RoleRider {
			return exceptions.NewBadRequestError(constants.MsgOrderBehaviorCommentRequiresCode)
		}
	}
	if req.Status == types.OrderStatusTypeCanceled && codeTrim != "" && strings.TrimSpace(req.Type) != "" {
		return exceptions.NewBadRequestError(constants.MsgInvalidInput)
	}

	prevOrderStatus := order.Status

	roles := make([]string, 0)

	// user
	if order.ProfileID == profileID {
		roles = append(roles, constants.RoleUser)
	}

	// store
	store, err := o.storeRepo.FindStoreByStoreID(ctx, order.StoreID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	if store != nil && store.ProfileID == profileID {
		roles = append(roles, constants.RoleStore)
	}

	// rider (delivery only): assign rider when accepting a job; on cancel, grant rider role if pending offer without assigning
	if order.OrderType == types.TransportTypeDelivery {
		var rider *entity.Rider
		if order.RiderID != nil {
			rider, err = o.riderRepo.FindByID(ctx, *order.RiderID)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalServerError)
			}
		} else if order.Status == types.OrderStatusTypeFinding && req.Status != types.OrderStatusTypeCanceled {
			// assign rider_id only when: delivery + status finding + no rider assigned yet + this rider has a valid (pending, non-expired) offer
			rider, err = o.riderRepo.FindByProfileID(ctx, profileID)
			if err == nil && rider != nil {
				validOffer, errOffer := o.orderJobOfferRepo.HasValidPendingOfferForOrder(ctx, order.OrderID, profileID, time.Now())
				if errOffer != nil || !validOffer {
					return exceptions.NewForbiddenError("job offer has expired or was not offered to you")
				}
				if err := o.orderRepo.UpdateRiderFromRiderID(ctx, order.OrderID, rider.RiderID); err != nil {
					return exceptions.NewInternalServerError(constants.MsgRiderUpdatedFail)
				}
				// clear pending timer and DB offers for this order
				o.clearPendingOffer(ctx, order.OrderID)
				// also clear other pending, non-expired offers for this rider so they can be re-offered later
				if o.orderJobOfferRepo != nil {
					_ = o.orderJobOfferRepo.DeletePendingByRiderProfileID(ctx, rider.ProfileID, time.Now())
				}
				// rider just accepted a job: mark them as not-ready so they won't receive new offers
				if o.wsService != nil {
					o.wsService.SetRiderNotReady(rider.ProfileID)
				}
				// reload order so in-memory order has rider_id for later use (e.g. notifications use order.RiderID)
				if reloaded, reloadErr := o.orderRepo.FindOrderByID(ctx, order.OrderID); reloadErr == nil && reloaded != nil {
					order = reloaded
				}
			}
		} else if order.Status == types.OrderStatusTypeFinding && req.Status == types.OrderStatusTypeCanceled {
			rider, err = o.riderRepo.FindByProfileID(ctx, profileID)
			if err != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalServerError)
			}
			if rider != nil && o.orderJobOfferRepo != nil {
				valid, errOffer := o.orderJobOfferRepo.HasValidPendingOfferForOrder(ctx, order.OrderID, profileID, time.Now())
				if errOffer != nil || !valid {
					rider = nil
				}
			} else {
				rider = nil
			}
		}
		if rider != nil && rider.ProfileID == profileID {
			roles = append(roles, constants.RoleRider)
		}
	}

	allowed := false

	for _, role := range roles {
		if canUpdateOrderStatus(role, order, req.Status) {
			allowed = true
			break
		}
	}

	if !allowed {
		return exceptions.NewForbiddenError(constants.MsgForbidden)
	}

	var cancelRecord *usecase.RecordBehaviorScoreInput
	if req.Status == types.OrderStatusTypeCanceled {
		if codeTrim != "" {
			cancelRoles, errRoles := o.resolveParticipantRolesForCancel(ctx, order, profileID)
			if errRoles != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalServerError)
			}
			actorRole, ok := cancelBehaviorActorRole(codeTrim)
			if !ok {
				return exceptions.NewBadRequestError(constants.MsgInvalidCancelBehaviorCode)
			}
			if !slices.Contains(cancelRoles, actorRole) {
				return exceptions.NewForbiddenError(constants.MsgCancelBehaviorForbiddenForRole)
			}
			hasRider := order.RiderID != nil
			if !isCancelBehaviorCodeAllowed(order.OrderType, actorRole, order.Status, codeTrim, hasRider) {
				return exceptions.NewBadRequestError(constants.MsgCancelBehaviorOrderMismatch)
			}
			var buildErr error
			cancelRecord, buildErr = buildRecordBehaviorInputFromOrder(order, codeTrim)
			if buildErr != nil {
				if errors.Is(buildErr, errCancelBehaviorOrderMismatch) {
					return exceptions.NewBadRequestError(constants.MsgCancelBehaviorOrderMismatch)
				}
				return exceptions.NewBadRequestError(constants.MsgInvalidCancelBehaviorCode)
			}
			cancelRecord.Comment = commentOut
		} else {
			cancelRoles, errRoles := o.resolveParticipantRolesForCancel(ctx, order, profileID)
			if errRoles != nil {
				return exceptions.NewInternalServerError(constants.MsgInternalServerError)
			}
			onlyCustomer := len(cancelRoles) == 1 && cancelRoles[0] == constants.RoleUser
			if onlyCustomer {
				if strings.TrimSpace(req.Type) != "" {
					return exceptions.NewBadRequestError(constants.MsgOrderCancelTypeRiderStoreOnly)
				}
				cancelRecord = nil
			} else {
				typeLower := strings.ToLower(strings.TrimSpace(req.Type))
				if typeLower == "" {
					return exceptions.NewBadRequestError(constants.MsgOrderCancelTypeRequired)
				}
				if typeLower != constants.RoleRider && typeLower != constants.RoleStore {
					return exceptions.NewBadRequestError(constants.MsgOrderCancelTypeRiderStoreOnly)
				}
				if !slices.Contains(cancelRoles, typeLower) {
					return exceptions.NewForbiddenError(constants.MsgOrderCancelTypeForbidden)
				}
				var buildErr error
				cancelRecord, buildErr = o.buildCancelSelfPenaltyRecord(ctx, order, typeLower, profileID)
				if buildErr != nil {
					return exceptions.NewInternalServerError(constants.MsgInternalServerError)
				}
				cancelRecord.Comment = commentOut
			}
		}
	}

	if err := o.txManager.Do(ctx, func(ctx context.Context) error {
		if err := o.orderRepo.UpdateStatus(ctx, order.OrderID, req.Status); err != nil {
			return err
		}
		if req.Status == types.OrderStatusTypeCompleted {
			orderID := order.OrderID
			// +3 for user (customer)
			if err := o.behaviorScoreUC.RecordEventInTx(ctx, &usecase.RecordBehaviorScoreInput{
				EventCode:       types.BehaviorEventCodeOrderCompletedUser,
				OrderID:         &orderID,
				TargetProfileID: &order.ProfileID,
			}); err != nil {
				return err
			}
			// +3 for store
			if err := o.behaviorScoreUC.RecordEventInTx(ctx, &usecase.RecordBehaviorScoreInput{
				EventCode:     types.BehaviorEventCodeOrderCompletedStore,
				OrderID:       &orderID,
				TargetStoreID: &order.StoreID,
			}); err != nil {
				return err
			}
			// +3 for rider (if delivery)
			if order.OrderType == types.TransportTypeDelivery && order.RiderID != nil {
				riderID := *order.RiderID
				if err := o.behaviorScoreUC.RecordEventInTx(ctx, &usecase.RecordBehaviorScoreInput{
					EventCode:     types.BehaviorEventCodeOrderCompletedRider,
					OrderID:       &orderID,
					TargetRiderID: &riderID,
				}); err != nil {
					return err
				}
			}
		}
		if req.Status == types.OrderStatusTypeCanceled && cancelRecord != nil {
			if err := o.behaviorScoreUC.RecordEventInTx(ctx, cancelRecord); err != nil {
				return err
			}
		}
		return nil
	}); err != nil {
		return exceptions.NewInternalServerError(constants.MsgOrderUpdatedFail)
	}

	// Clear pending-accept timer when status changes from Pending to anything else
	if prevOrderStatus == types.OrderStatusTypePending && req.Status != types.OrderStatusTypePending {
		o.clearPendingAcceptTimer(order.OrderID)
	}

	if req.Status == types.OrderStatusTypeCanceled && order.OrderType == types.TransportTypeDelivery {
		o.clearPendingOffer(ctx, order.OrderID)
	}

	// When status transitions to Finding (delivery, no rider yet), send job offers to ready riders.
	if req.Status == types.OrderStatusTypeFinding && order.OrderType == types.TransportTypeDelivery && order.RiderID == nil {
		o.sendJobOffersForOrder(ctx, order.OrderID, order.StoreID, time.Now())
	}

	o.broadcastOrderStatusChangeAfterUpdate(ctx, order.OrderID, req.Status, roles)

	return nil
}

func (o *OrderUsecaseImpl) resolveParticipantRolesForCancel(ctx context.Context, order *entity.Order, profileID uuid.UUID) ([]string, error) {
	roles := make([]string, 0)
	if order.ProfileID == profileID {
		roles = append(roles, constants.RoleUser)
	}
	store, err := o.storeRepo.FindStoreByStoreID(ctx, order.StoreID)
	if err != nil {
		return nil, err
	}
	if store != nil && store.ProfileID == profileID {
		roles = append(roles, constants.RoleStore)
	}
	if order.OrderType == types.TransportTypeDelivery {
		var rider *entity.Rider
		if order.RiderID != nil {
			rider, err = o.riderRepo.FindByID(ctx, *order.RiderID)
			if err != nil {
				return nil, err
			}
		} else if order.Status == types.OrderStatusTypeFinding {
			rider, err = o.riderRepo.FindByProfileID(ctx, profileID)
			if err != nil {
				return nil, err
			}
			if rider != nil && o.orderJobOfferRepo != nil {
				valid, errOffer := o.orderJobOfferRepo.HasValidPendingOfferForOrder(ctx, order.OrderID, profileID, time.Now())
				if errOffer != nil || !valid {
					rider = nil
				}
			} else if rider != nil && o.orderJobOfferRepo == nil {
				rider = nil
			}
		}
		if rider != nil && rider.ProfileID == profileID {
			roles = append(roles, constants.RoleRider)
		}
	}
	return roles, nil
}

func (o *OrderUsecaseImpl) buildCancelSelfPenaltyRecord(ctx context.Context, order *entity.Order, actorRole string, profileID uuid.UUID) (*usecase.RecordBehaviorScoreInput, error) {
	var code string
	switch actorRole {
	case constants.RoleStore:
		code = types.BehaviorEventCodeOrderCanceledByStore
	case constants.RoleRider:
		code = types.BehaviorEventCodeOrderCanceledByRider
	default:
		return nil, errInvalidBehaviorEventCode
	}
	if actorRole == constants.RoleRider && order.RiderID == nil {
		rider, err := o.riderRepo.FindByProfileID(ctx, profileID)
		if err != nil || rider == nil {
			return nil, errCancelBehaviorOrderMismatch
		}
		orderID := order.OrderID
		rid := rider.RiderID
		return &usecase.RecordBehaviorScoreInput{
			EventCode:     code,
			OrderID:       &orderID,
			TargetRiderID: &rid,
		}, nil
	}
	return buildRecordBehaviorInputFromOrder(order, code)
}

// ReportOrderStoreBehavior records allowlisted behavior events for customer or store (no order status change).
func (o *OrderUsecaseImpl) ReportOrderStoreBehavior(ctx context.Context, req *model.OrderBehaviorReportRequest) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	order, err := o.orderRepo.FindOrderByID(ctx, req.OrderID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	if order == nil {
		return exceptions.NewNotFoundError(constants.MsgOrderNotFound)
	}
	if order.Status == types.OrderStatusTypeCanceled {
		return exceptions.NewBadRequestError(constants.MsgOrderBehaviorReportBadStatus)
	}

	commentOut, err := validateOptionalBehaviorComment(req.Comment)
	if err != nil {
		if errors.Is(err, errBehaviorCommentTooLong) {
			return exceptions.NewBadRequestError(constants.MsgOrderBehaviorCommentTooLong)
		}
		return exceptions.NewBadRequestError(constants.MsgInvalidInput)
	}

	code := normalizeBehaviorEventCode(req.BehaviorEventCode)

	isCustomer := order.ProfileID == profileID
	isStore := false
	store, err := o.storeRepo.FindStoreByStoreID(ctx, order.StoreID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	if store != nil && store.ProfileID == profileID {
		isStore = true
	}
	if !isCustomer && !isStore {
		return exceptions.NewForbiddenError(constants.MsgOrderBehaviorReportNotParticipant)
	}

	switch code {
	case types.BehaviorEventCodeStoreCustomerWrongOrMissing:
		if !isCustomer {
			return exceptions.NewForbiddenError(constants.MsgOrderBehaviorReportWrongRoleForCode)
		}
	case types.BehaviorEventCodeRiderDeliveryLateOrNoShow:
		if !isCustomer {
			return exceptions.NewForbiddenError(constants.MsgOrderBehaviorReportWrongRoleForCode)
		}
		if order.OrderType != types.TransportTypeDelivery ||
			order.Status != types.OrderStatusTypeDelivering ||
			order.RiderID == nil {
			return exceptions.NewBadRequestError(constants.MsgOrderBehaviorReportOrderStateMismatch)
		}
	case types.BehaviorEventCodeRiderStoreNoContactOrNoShow:
		if !isStore {
			return exceptions.NewForbiddenError(constants.MsgOrderBehaviorReportWrongRoleForCode)
		}
		if order.OrderType != types.TransportTypeDelivery ||
			order.Status != types.OrderStatusTypePickingUp ||
			order.RiderID == nil {
			return exceptions.NewBadRequestError(constants.MsgOrderBehaviorReportOrderStateMismatch)
		}
	default:
		return exceptions.NewBadRequestError(constants.MsgOrderBehaviorReportInvalid)
	}

	in, err := buildRecordBehaviorInputFromOrder(order, code)
	if err != nil {
		if errors.Is(err, errCancelBehaviorOrderMismatch) {
			return exceptions.NewBadRequestError(constants.MsgCancelBehaviorOrderMismatch)
		}
		return exceptions.NewBadRequestError(constants.MsgOrderBehaviorReportInvalid)
	}
	in.Comment = commentOut

	if err := o.behaviorScoreUC.RecordEvent(ctx, in); err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	return nil
}

// broadcastOrderStatusChangeAfterUpdate emits order_tracking, order_status_update (to order room and relevant profiles),
// optional notifications, and clears in-memory rider GPS when status is completed or canceled.
// Call after the order row status is persisted.
func (o *OrderUsecaseImpl) broadcastOrderStatusChangeAfterUpdate(ctx context.Context, orderID int64, newStatus types.OrderStatusType, updaterRoles []string) {
	if o.wsService == nil && o.notificationUC == nil {
		return
	}
	updatedOrder, err := o.orderRepo.FindOrderByID(ctx, orderID)
	if err != nil {
		slog.Warn("Failed to fetch updated order for broadcast after status change", "order_id", orderID, "error", err)
		return
	}
	if updatedOrder == nil {
		return
	}

	if o.wsService != nil {
		orderDetail := o.convertOrderToDetailResponse(updatedOrder)
		o.mergeRiderLocationIntoDetail(orderDetail, orderID)
		o.wsService.SendToOrderRoom(orderID, constants.EventOrderTracking, orderDetail)

		statusResponse := o.convertOrderToStatusResponse(updatedOrder)
		statusPayload := []*model.OrderStatusResponse{statusResponse}
		o.wsService.SendToOrderRoom(orderID, constants.EventOrderStatusUpdate, statusPayload)

		o.wsService.SendToProfile(updatedOrder.ProfileID, constants.EventOrderStatusUpdate, statusPayload)

		store, err := o.storeRepo.FindStoreByStoreID(ctx, updatedOrder.StoreID)
		if err == nil && store != nil {
			o.wsService.SendToProfile(store.ProfileID, constants.EventOrderStatusUpdate, statusPayload)
		}

		if updatedOrder.OrderType == types.TransportTypeDelivery && updatedOrder.RiderID != nil {
			rider, err := o.riderRepo.FindByID(ctx, *updatedOrder.RiderID)
			if err == nil && rider != nil {
				o.wsService.SendToProfile(rider.ProfileID, constants.EventOrderStatusUpdate, statusPayload)
			}
		}
		if newStatus == types.OrderStatusTypeCompleted || newStatus == types.OrderStatusTypeCanceled {
			o.wsService.ClearRiderLocation(orderID)
		}
	}

	if o.notificationUC != nil {
		route := "/orders/" + fmt.Sprintf("%d", orderID)
		data := map[string]interface{}{
			"order_id": orderID,
			"status":   newStatus,
		}

		store, _ := o.storeRepo.FindStoreByStoreID(ctx, updatedOrder.StoreID)
		storeName := ""
		if store != nil {
			storeName = store.StoreName
		}

		statusTH := constants.OrderStatusLabelTH(newStatus)
		if !slices.Contains(updaterRoles, constants.RoleUser) {
			_ = o.notificationUC.CreateNotification(ctx, &model.NotificationCreateInput{
				ProfileID: updatedOrder.ProfileID,
				Role:      constants.RoleUser,
				Type:      constants.NotifTypeOrderStatus,
				Title:     constants.NotifTitleOrderStatusUpdated,
				Body:      constants.NotifBodyOrderStatusUpdated(storeName, statusTH),
				Route:     route,
				Data:      data,
			})
		}
		if store != nil && !slices.Contains(updaterRoles, constants.RoleStore) {
			_ = o.notificationUC.CreateNotification(ctx, &model.NotificationCreateInput{
				ProfileID: store.ProfileID,
				Role:      constants.RoleStore,
				Type:      constants.NotifTypeOrderStatus,
				Title:     constants.NotifTitleOrderStatusUpdated,
				Body:      constants.NotifBodyOrderStatusUpdated(storeName, statusTH),
				Route:     route,
				Data:      data,
			})
		}

		if updatedOrder.OrderType == types.TransportTypeDelivery && updatedOrder.RiderID != nil {
			rider, _ := o.riderRepo.FindByID(ctx, *updatedOrder.RiderID)
			if rider != nil && !slices.Contains(updaterRoles, constants.RoleRider) {
				_ = o.notificationUC.CreateNotification(ctx, &model.NotificationCreateInput{
					ProfileID: rider.ProfileID,
					Role:      constants.RoleRider,
					Type:      constants.NotifTypeOrderStatus,
					Title:     constants.NotifTitleOrderStatusUpdated,
					Body:      constants.NotifBodyOrderStatusUpdated(storeName, statusTH),
					Route:     route,
					Data:      data,
				})
			}
		}
	}
}

// UpdateRiderLocation updates the rider's lat/long for an order (only when rider has accepted that order) and broadcasts via order_tracking.
func (o *OrderUsecaseImpl) UpdateRiderLocation(ctx context.Context, orderID int64, latitude, longitude float64) error {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	order, err := o.orderRepo.FindOrderByID(ctx, orderID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgOrderCannotFound)
	}
	if order == nil {
		return exceptions.NewNotFoundError(constants.MsgOrderNotFound)
	}
	if order.OrderType != types.TransportTypeDelivery {
		return exceptions.NewForbiddenError("rider location is only for delivery orders")
	}
	if order.RiderID == nil {
		return exceptions.NewForbiddenError("no rider assigned to this order")
	}
	if order.Status == types.OrderStatusTypeCompleted || order.Status == types.OrderStatusTypeCanceled {
		return exceptions.NewBadRequestError(constants.MsgRiderLocationCompletedCanceled)
	}

	rider, err := o.riderRepo.FindByID(ctx, *order.RiderID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	if rider == nil || rider.ProfileID != profileID {
		return exceptions.NewForbiddenError(constants.MsgForbidden)
	}

	if o.wsService == nil {
		return exceptions.NewInternalServerError("WebSocket service is not available")
	}
	o.wsService.SetRiderLocation(orderID, latitude, longitude)

	updatedOrder, err := o.orderRepo.FindOrderByID(ctx, orderID)
	if err != nil || updatedOrder == nil {
		slog.Warn("Failed to fetch order for rider location broadcast", "order_id", orderID, "error", err)
		return nil // location was stored; broadcast is best-effort
	}
	orderDetail := o.convertOrderToDetailResponse(updatedOrder)
	o.mergeRiderLocationIntoDetail(orderDetail, orderID)
	o.wsService.SendToOrderRoom(orderID, constants.EventOrderTracking, orderDetail)
	return nil
}

// buildRiderInfoResponse builds RiderInfoResponse from rider entity.
// Rider full name always comes from Rider.FirstName/LastName (real name); phone from Profile when available.
func buildRiderInfoResponse(rider *entity.Rider) *model.RiderInfoResponse {
	if rider == nil {
		return nil
	}
	fullName := rider.GetFullName()
	phoneNumber := ""
	if rider.Profile != nil {
		phoneNumber = rider.Profile.PhoneNumber
	}
	return &model.RiderInfoResponse{
		RiderID:          rider.RiderID,
		RiderProfileID:   rider.ProfileID,
		RiderFullName:    fullName,
		RiderPhoneNumber: phoneNumber,
		RiderImageURL:    rider.ProfileImageURL,
		Rating:           rider.Rating,
	}
}

// convertOrderToDetailResponse converts order entity to OrderHistoryDetailReponse
func (o *OrderUsecaseImpl) convertOrderToDetailResponse(order *entity.Order) *model.OrderHistoryDetailReponse {
	customerInfo := model.CustomerInfoResponse{
		CustomerID:          order.ProfileID,
		CustomerFullName:    order.SnapshotCustomerName,
		CustomerPhoneNumber: order.SnapshotCustomerPhoneNumber,
		ShippingAddress:     &order.SnapshotCustomerAddress,
		ShippingAddressName: order.SnapshotCustomerAddressName,
		ShippingAddressNote: order.SnapshotAddressNote,
	}

	storeInfo := model.StoreInfoResponse{
		StoreID:     order.StoreID,
		StoreName:   order.SnapshotStoreName,
		PhoneNumber: order.SnapshotStorePhoneNumber,
		Address:     order.SnapshotStoreAddress,
	}

	itemsInfo := make([]model.OrderItemResponse, len(order.Items))
	for i, item := range order.Items {
		itemsInfo[i] = model.OrderItemResponse{
			OrderItemID:           item.OrderItemID,
			MenuID:                item.MenuID,
			Quantity:              item.Quantity,
			SnapshotMenuName:      item.SnapshotMenuName,
			SnapshotMenuPrice:     item.SnapshotMenuPrice,
			SnapshotMenuAttrValue: item.SnapshotMenuAttrValue,
			PriceAtPurchase:       item.PriceAtPurchase,
			AdditionalRequest:     item.AdditionalRequest,
		}
	}

	// Get transport price, default to 0 if nil
	transportPrice := 0.0
	if order.TransportPrice != nil {
		transportPrice = *order.TransportPrice
	}

	// Build rider info if rider exists (use Rider entity; fallback to Profile for name/phone)
	riderInfo := buildRiderInfoResponse(order.Rider)

	isStoreReviewed := false
	if o.storeReviewRepo != nil {
		sr, err := o.storeReviewRepo.FindByOrderAndReviewer(context.Background(), order.OrderID, order.ProfileID)
		if err != nil {
			slog.Warn("convertOrderToDetailResponse: store review lookup failed", "order_id", order.OrderID, "error", err)
		} else if sr != nil {
			isStoreReviewed = true
		}
	}

	isRiderReviewed := false
	if o.riderReviewRepo != nil && order.OrderType == types.TransportTypeDelivery && order.RiderID != nil {
		rr, err := o.riderReviewRepo.FindByOrderAndReviewer(context.Background(), order.OrderID, order.ProfileID)
		if err != nil {
			slog.Warn("convertOrderToDetailResponse: rider review lookup failed", "order_id", order.OrderID, "error", err)
		} else if rr != nil {
			isRiderReviewed = true
		}
	}

	orderDetail := &model.OrderHistoryDetailReponse{
		OrderID:           order.OrderID,
		OrderedAt:         order.CreatedAt.Format("2006-01-02 15:04:05"),
		CustomerInfo:      customerInfo,
		StoreInfo:         storeInfo,
		RiderInfo:         riderInfo,
		Status:            order.Status,
		PaymentType:       order.PaymentType,
		Items:             itemsInfo,
		TransportPrice:    transportPrice,
		OrderType:         order.OrderType,
		SnapshotLatitude:  &order.SnapshotCustomerLatitude,
		SnapshotLongitude: &order.SnapshotCustomerLongitude,
		IsStoreReviewed:   &isStoreReviewed,
		IsRiderReviewed:   &isRiderReviewed,
	}

	return orderDetail
}

// mergeRiderLocationIntoDetail fills RiderLatitude/RiderLongitude from in-memory store if available.
func (o *OrderUsecaseImpl) mergeRiderLocationIntoDetail(detail *model.OrderHistoryDetailReponse, orderID int64) {
	if detail == nil || o.wsService == nil {
		return
	}
	lat, lng, ok := o.wsService.GetRiderLocation(orderID)
	if !ok {
		return
	}
	detail.RiderLatitude = &lat
	detail.RiderLongitude = &lng
}

// TryOfferFindingOrders attempts to offer finding orders to ready riders (called when a rider becomes ready).
func (o *OrderUsecaseImpl) TryOfferFindingOrders(ctx context.Context) {
	if o.wsService == nil || o.orderJobOfferRepo == nil {
		slog.Debug("TryOfferFindingOrders: skipped (wsService or orderJobOfferRepo nil)")
		return
	}
	orders, err := o.orderRepo.FindFindingOrdersWithoutRider(ctx)
	if err != nil {
		slog.Warn("TryOfferFindingOrders: failed to load finding orders", "error", err)
		return
	}
	if len(orders) == 0 {
		slog.Debug("TryOfferFindingOrders: no finding orders without rider")
		return
	}
	readyCount := len(o.wsService.GetReadyRiders())
	slog.Info("TryOfferFindingOrders: attempting to offer", "finding_order_count", len(orders), "ready_rider_count", readyCount)
	for _, ord := range orders {
		if ord.OrderType != types.TransportTypeDelivery {
			continue
		}
		o.sendJobOffersForOrder(ctx, ord.OrderID, ord.StoreID, ord.UpdatedAt)
	}
}

// OnRiderNotReady is called when a rider sets themselves not ready. If they had pending job offers:
// - If rider has an active order: hard-delete those offers and re-offer to others (no penalty).
// - If rider has no active order: mark offers as expired (so rider stays in excluded list), deduct behavior score, then re-offer to others.
func (o *OrderUsecaseImpl) OnRiderNotReady(ctx context.Context, riderProfileID uuid.UUID) {
	if o.orderJobOfferRepo == nil {
		return
	}
	now := time.Now()
	orderIDs, err := o.orderJobOfferRepo.FindPendingOrderIDsByRiderProfileID(ctx, riderProfileID, now)
	if err != nil || len(orderIDs) == 0 {
		return
	}
	hasActiveOrder := o.riderHasOtherActiveOrder(ctx, riderProfileID, 0)

	if hasActiveOrder {
		// Rider has a job already: delete pending offers so orders can be re-offered to others; no penalty.
		_ = o.orderJobOfferRepo.DeletePendingByRiderProfileID(ctx, riderProfileID, now)
		o.TryOfferFindingOrders(ctx)
		return
	}

	// No active order: mark offers as expired (rider stays in excluded list), deduct score, then re-offer.
	offerIDs, err := o.orderJobOfferRepo.FindPendingOfferIDsByRiderProfileID(ctx, riderProfileID, now)
	if err == nil && len(offerIDs) > 0 {
		_ = o.orderJobOfferRepo.UpdateStatusToExpired(ctx, offerIDs)
	}
	rider, _ := o.riderRepo.FindByProfileID(ctx, riderProfileID)
	if rider != nil && o.behaviorScoreUC != nil {
		var orderIDForEvent *int64
		if len(orderIDs) > 0 {
			orderIDForEvent = &orderIDs[0]
		}
		_ = o.behaviorScoreUC.RecordEvent(ctx, &usecase.RecordBehaviorScoreInput{
			EventCode:     types.BehaviorEventCodeRiderNotReadyWithPendingOffers,
			OrderID:       orderIDForEvent,
			TargetRiderID: &rider.RiderID,
			Comment:       nil,
		})
		slog.Info("Rider not ready with pending offers: marked expired, deducted behavior score", "rider_id", rider.RiderID, "profile_id", riderProfileID, "pending_order_count", len(orderIDs))
	}
	o.TryOfferFindingOrders(ctx)
}

// clearPendingOffer stops the timer, removes the pending offer for the order, and deletes job offers from DB.
func (o *OrderUsecaseImpl) clearPendingOffer(ctx context.Context, orderID int64) {
	o.pendingOfferMu.Lock()
	if p, ok := o.pendingOffers[orderID]; ok {
		if p.timer != nil {
			p.timer.Stop()
		}
		delete(o.pendingOffers, orderID)
	}
	o.pendingOfferMu.Unlock()
	_ = o.orderJobOfferRepo.DeleteByOrderID(ctx, orderID)
}

// startPendingAcceptTimer starts a 10-minute timer; when it fires, the order is canceled if still pending.
func (o *OrderUsecaseImpl) startPendingAcceptTimer(orderID int64) {
	o.pendingAcceptMu.Lock()
	if existing, ok := o.pendingAcceptTimers[orderID]; ok && existing != nil {
		existing.Stop()
	}
	timer := time.AfterFunc(constants.PendingAcceptTimeoutDuration, func() {
		o.onPendingAcceptTimeout(orderID)
	})
	o.pendingAcceptTimers[orderID] = timer
	o.pendingAcceptMu.Unlock()
}

// clearPendingAcceptTimer stops the pending-accept timer and removes it from the map.
func (o *OrderUsecaseImpl) clearPendingAcceptTimer(orderID int64) {
	o.pendingAcceptMu.Lock()
	defer o.pendingAcceptMu.Unlock()
	if t, ok := o.pendingAcceptTimers[orderID]; ok && t != nil {
		t.Stop()
		delete(o.pendingAcceptTimers, orderID)
	}
}

// onPendingAcceptTimeout is called when the store did not accept the order within 10 minutes; cancel the order if still pending.
func (o *OrderUsecaseImpl) onPendingAcceptTimeout(orderID int64) {
	o.pendingAcceptMu.Lock()
	delete(o.pendingAcceptTimers, orderID)
	o.pendingAcceptMu.Unlock()

	ctx := context.Background()
	order, err := o.orderRepo.FindOrderByID(ctx, orderID)
	if err != nil || order == nil {
		return
	}
	if order.Status != types.OrderStatusTypePending {
		return
	}
	if err := o.orderRepo.UpdateStatus(ctx, orderID, types.OrderStatusTypeCanceled); err != nil {
		slog.Warn("Failed to cancel order on pending accept timeout", "order_id", orderID, "error", err)
		return
	}
	o.recordStoreAutoCancelPenalty(ctx, order)
	slog.Info("Order canceled: store did not accept within timeout", "order_id", orderID)
	o.broadcastOrderStatusChangeAfterUpdate(ctx, orderID, types.OrderStatusTypeCanceled, nil)
}

// riderHasOtherActiveOrder returns true if the rider (by profileID) has another active order assigned to them (excluding excludeOrderID).
func (o *OrderUsecaseImpl) riderHasOtherActiveOrder(ctx context.Context, profileID uuid.UUID, excludeOrderID int64) bool {
	orders, err := o.orderRepo.FindActiveOrdersByProfileID(ctx, profileID)
	if err != nil || len(orders) == 0 {
		return false
	}
	for _, ord := range orders {
		if ord.OrderID == excludeOrderID {
			continue
		}
		if ord.RiderID != nil && ord.Rider != nil && ord.Rider.ProfileID == profileID {
			return true
		}
	}
	return false
}

// sendJobOffersForOrder gets ready riders, ranks by distance/behavior/rating, sends job_offer to 1 rider, persists to DB, and starts timeout timer.
// findingStartedAt: when finding started; after constants.MaxFindingDuration order is canceled.
func (o *OrderUsecaseImpl) sendJobOffersForOrder(ctx context.Context, orderID int64, storeID int64, findingStartedAt time.Time) {
	if o.wsService == nil {
		return
	}
	order, err := o.orderRepo.FindOrderByID(ctx, orderID)
	if err != nil || order == nil {
		slog.Warn("Order not found for job offer", "order_id", orderID, "error", err)
		return
	}
	if order.Status != types.OrderStatusTypeFinding || order.RiderID != nil {
		return
	}
	if time.Since(findingStartedAt) > constants.MaxFindingDuration {
		_ = o.orderRepo.UpdateStatus(ctx, orderID, types.OrderStatusTypeCanceled)
		slog.Info("Order canceled: finding duration exceeded", "order_id", orderID, "duration", time.Since(findingStartedAt))
		o.broadcastOrderStatusChangeAfterUpdate(ctx, orderID, types.OrderStatusTypeCanceled, nil)
		return
	}
	store, err := o.storeRepo.FindStoreByStoreID(ctx, storeID)
	if err != nil || store == nil {
		slog.Warn("Store not found for job offer", "order_id", orderID, "store_id", storeID)
		return
	}
	readyList := o.wsService.GetReadyRiders()
	if len(readyList) == 0 {
		slog.Debug("sendJobOffersForOrder: no ready riders", "order_id", orderID)
		return
	}
	excludedRiderIDs, _ := o.orderJobOfferRepo.FindOfferedRiderIDsByOrderID(ctx, orderID)
	excludedRiderSet := make(map[int64]struct{})
	for _, rid := range excludedRiderIDs {
		excludedRiderSet[rid] = struct{}{}
	}
	profileIDs := make([]uuid.UUID, len(readyList))
	readyByProfile := make(map[uuid.UUID]struct{ Latitude, Longitude float64 })
	for i, r := range readyList {
		profileIDs[i] = r.ProfileID
		readyByProfile[r.ProfileID] = struct{ Latitude, Longitude float64 }{r.Latitude, r.Longitude}
	}
	riders, err := o.riderRepo.FindRidersByProfileIDs(ctx, profileIDs)
	if err != nil {
		slog.Warn("sendJobOffersForOrder: FindRidersByProfileIDs failed", "order_id", orderID, "error", err)
		return
	}
	if len(riders) == 0 {
		slog.Warn("sendJobOffersForOrder: no riders in DB for ready profiles (profile must have riders row, not banned)", "order_id", orderID, "ready_profile_count", len(profileIDs))
		return
	}
	type riderScore struct {
		rider     *entity.Rider
		profileID uuid.UUID
		score     float64
	}
	scores := make([]riderScore, 0, len(riders))
	for _, rider := range riders {
		if _, excluded := excludedRiderSet[rider.RiderID]; excluded {
			continue
		}
		loc, ok := readyByProfile[rider.ProfileID]
		if !ok {
			continue
		}
		distKm := utils.CalculateDistance(store.Latitude, store.Longitude, loc.Latitude, loc.Longitude)
		rating := 0.0
		if rider.Rating != nil {
			rating = *rider.Rating
		}
		score := float64(rider.BehaviorScore) + rating*10 - distKm
		scores = append(scores, riderScore{rider: rider, profileID: rider.ProfileID, score: score})
	}
	if len(scores) == 0 {
		// No riders available to offer right now (all excluded or not ready).
		// Order has not exceeded MaxFindingDuration yet, so do not cancel.
		// Let onJobOfferTimeout / TryOfferFindingOrders call this again next round.
		slog.Info("No candidate riders to offer right now", "order_id", orderID)
		return
	}
	sort.Slice(scores, func(i, j int) bool { return scores[j].score < scores[i].score })
	n := constants.JobOfferTopN
	if n > len(scores) {
		n = len(scores)
	}
	topN := scores[:n]
	now := time.Now()
	expiresAt := now.Add(constants.JobOfferTimeoutSec * time.Second)
	transportPrice := 0.0
	if order.TransportPrice != nil {
		transportPrice = *order.TransportPrice
	}
	orderResp := model.OrderHistoryResponse{
		OrderID:        order.OrderID,
		OrderedAt:      order.CreatedAt.Format("2006-01-02 15:04:05"),
		StoreName:      order.SnapshotStoreName,
		OrderType:      order.OrderType,
		TotalPrice:     order.TotalPrice,
		Status:         order.Status,
		TransportPrice: transportPrice,
		ShippingInfo:   order.SnapshotCustomerName,
		StoreInfo: &model.StoreInfoResponse{
			StoreID:     store.StoreID,
			StoreName:   store.StoreName,
			PhoneNumber: store.PhoneNumber,
			Address:     store.Address,
		},
		CustomerInfo: &model.CustomerInfoResponse{
			CustomerID:          order.ProfileID,
			CustomerFullName:    order.SnapshotCustomerName,
			CustomerPhoneNumber: order.SnapshotCustomerPhoneNumber,
			ShippingAddress:     &order.SnapshotCustomerAddress,
			ShippingAddressName: order.SnapshotCustomerAddressName,
			ShippingAddressNote: order.SnapshotAddressNote,
		},
		RiderInfo: nil, // no rider assigned yet
	}
	payload := &model.OrderHistoryWithJobOfferResponse{
		OrderHistoryResponse: orderResp,
		JobOffer: model.JobOfferExpiry{
			ExpiresAtUnix:    expiresAt.Unix(),
			ExpiresInSeconds: constants.JobOfferTimeoutSec,
		},
	}
	first := topN[0]
	offer := &entity.OrderJobOffer{
		OrderID:   orderID,
		RiderID:   first.rider.RiderID,
		OfferedAt: now,
		ExpiresAt: expiresAt,
		Status:    entity.JobOfferStatusPending,
	}
	if err := o.orderJobOfferRepo.Create(ctx, offer); err != nil {
		slog.Warn("Failed to persist job offer", "order_id", orderID, "rider_id", first.rider.RiderID, "error", err)
		return
	}
	_ = o.wsService.SendToProfile(first.profileID, constants.EventJobOffer, payload)
	slog.Info("sendJobOffersForOrder: job_offer sent", "order_id", orderID, "rider_profile_id", first.profileID)
	orderIDCopy := orderID
	timer := time.AfterFunc(constants.JobOfferTimeoutSec*time.Second, func() {
		o.onJobOfferTimeout(orderIDCopy)
	})
	o.pendingOfferMu.Lock()
	if existing, ok := o.pendingOffers[orderID]; ok && existing.timer != nil {
		existing.timer.Stop()
	}
	o.pendingOffers[orderID] = &pendingOffer{
		profileIDs:         []uuid.UUID{first.profileID},
		excludedProfileIDs: nil, // excluded now from DB
		findingStartedAt:   findingStartedAt,
		timer:              timer,
	}
	o.pendingOfferMu.Unlock()
}

// onJobOfferTimeout is called when no rider accepted in time: penalize offered riders (unless they have another active order), then re-offer to next batch or cancel.
func (o *OrderUsecaseImpl) onJobOfferTimeout(orderID int64) {
	ctx := context.Background()
	order, err := o.orderRepo.FindOrderByID(ctx, orderID)
	if err != nil || order == nil {
		return
	}
	if order.RiderID != nil {
		// Someone accepted; clear pending only (no penalty, no re-offer)
		o.clearPendingOffer(ctx, orderID)
		return
	}

	o.pendingOfferMu.Lock()
	p, ok := o.pendingOffers[orderID]
	if !ok || p == nil {
		o.pendingOfferMu.Unlock()
		return
	}
	findingStartedAt := p.findingStartedAt
	if p.timer != nil {
		p.timer.Stop()
	}
	delete(o.pendingOffers, orderID)
	o.pendingOfferMu.Unlock()

	// Get expired offers from DB and penalize riders who don't have another active order
	expiredOffers, err := o.orderJobOfferRepo.FindPendingExpiredByOrderID(ctx, orderID, time.Now())
	if err != nil {
		slog.Warn("Failed to load expired job offers", "order_id", orderID, "error", err)
		o.sendJobOffersForOrder(ctx, orderID, order.StoreID, findingStartedAt)
		return
	}
	offerIDs := make([]int64, 0, len(expiredOffers))
	for _, off := range expiredOffers {
		offerIDs = append(offerIDs, off.OrderJobOfferID)
		rider, err := o.riderRepo.FindByID(ctx, off.RiderID)
		if err != nil || rider == nil {
			continue
		}
		if o.riderHasOtherActiveOrder(ctx, rider.ProfileID, orderID) {
			continue
		}
		riderID := rider.RiderID
		_ = o.behaviorScoreUC.RecordEvent(ctx, &usecase.RecordBehaviorScoreInput{
			EventCode:     types.BehaviorEventCodeRiderJobOfferTimeout,
			OrderID:       &orderID,
			TargetRiderID: &riderID,
		})
	}
	_ = o.orderJobOfferRepo.UpdateStatusToExpired(ctx, offerIDs)

	o.sendJobOffersForOrder(ctx, orderID, order.StoreID, findingStartedAt)
}

// RecoverPendingAcceptTimers recovers pending-accept timers on startup: cancel orders past 10 min, set timers for the rest.
func (o *OrderUsecaseImpl) RecoverPendingAcceptTimers(ctx context.Context) {
	orders, err := o.orderRepo.FindPendingOrders(ctx)
	if err != nil {
		slog.Warn("RecoverPendingAcceptTimers: failed to load pending orders", "error", err)
		return
	}
	now := time.Now()
	for _, ord := range orders {
		deadline := ord.CreatedAt.Add(constants.PendingAcceptTimeoutDuration)
		if now.After(deadline) {
			_ = o.orderRepo.UpdateStatus(ctx, ord.OrderID, types.OrderStatusTypeCanceled)
			o.recordStoreAutoCancelPenalty(ctx, ord)
			slog.Info("Recover: canceled pending order (timeout)", "order_id", ord.OrderID)
			o.broadcastOrderStatusChangeAfterUpdate(ctx, ord.OrderID, types.OrderStatusTypeCanceled, nil)
		} else {
			remaining := time.Until(deadline)
			if remaining > 0 {
				o.startPendingAcceptTimerWithRemaining(ord.OrderID, remaining)
			}
		}
	}
}

// recordStoreAutoCancelPenalty deducts store behavior score for system auto-cancel on pending timeout.
// This is best-effort and must not block order status update/broadcast.
func (o *OrderUsecaseImpl) recordStoreAutoCancelPenalty(ctx context.Context, order *entity.Order) {
	if o.behaviorScoreUC == nil || order == nil {
		return
	}
	orderID := order.OrderID
	storeID := order.StoreID
	if err := o.behaviorScoreUC.RecordEvent(ctx, &usecase.RecordBehaviorScoreInput{
		EventCode:     types.BehaviorEventCodeOrderCanceledByStore,
		OrderID:       &orderID,
		TargetStoreID: &storeID,
	}); err != nil {
		slog.Warn(
			"Failed to record store penalty for pending timeout auto-cancel",
			"order_id",
			orderID,
			"store_id",
			storeID,
			"error",
			err,
		)
	}
}

// startPendingAcceptTimerWithRemaining sets a timer for the given remaining duration (for recovery).
func (o *OrderUsecaseImpl) startPendingAcceptTimerWithRemaining(orderID int64, remaining time.Duration) {
	o.pendingAcceptMu.Lock()
	if existing, ok := o.pendingAcceptTimers[orderID]; ok && existing != nil {
		existing.Stop()
	}
	timer := time.AfterFunc(remaining, func() {
		o.onPendingAcceptTimeout(orderID)
	})
	o.pendingAcceptTimers[orderID] = timer
	o.pendingAcceptMu.Unlock()
}

// RecoverFindingJobOffers recovers finding orders on startup: process expired offers (penalize), re-offer or cancel.
func (o *OrderUsecaseImpl) RecoverFindingJobOffers(ctx context.Context) {
	orders, err := o.orderRepo.FindFindingOrdersWithoutRider(ctx)
	if err != nil {
		slog.Warn("RecoverFindingJobOffers: failed to load finding orders", "error", err)
		return
	}
	now := time.Now()
	for _, ord := range orders {
		findingStartedAt := ord.UpdatedAt
		if now.Sub(findingStartedAt) > constants.MaxFindingDuration {
			_ = o.orderRepo.UpdateStatus(ctx, ord.OrderID, types.OrderStatusTypeCanceled)
			_ = o.orderJobOfferRepo.DeleteByOrderID(ctx, ord.OrderID)
			slog.Info("Recover: canceled finding order (timeout)", "order_id", ord.OrderID)
			o.broadcastOrderStatusChangeAfterUpdate(ctx, ord.OrderID, types.OrderStatusTypeCanceled, nil)
			continue
		}
		expiredOffers, err := o.orderJobOfferRepo.FindPendingExpiredByOrderID(ctx, ord.OrderID, now)
		if err != nil {
			continue
		}
		offerIDs := make([]int64, 0, len(expiredOffers))
		for _, off := range expiredOffers {
			offerIDs = append(offerIDs, off.OrderJobOfferID)
			rider, err := o.riderRepo.FindByID(ctx, off.RiderID)
			if err != nil || rider == nil {
				continue
			}
			if o.riderHasOtherActiveOrder(ctx, rider.ProfileID, ord.OrderID) {
				continue
			}
			riderID := rider.RiderID
			_ = o.behaviorScoreUC.RecordEvent(ctx, &usecase.RecordBehaviorScoreInput{
				EventCode:     types.BehaviorEventCodeRiderJobOfferTimeout,
				OrderID:       &ord.OrderID,
				TargetRiderID: &riderID,
			})
		}
		_ = o.orderJobOfferRepo.UpdateStatusToExpired(ctx, offerIDs)
		o.sendJobOffersForOrder(ctx, ord.OrderID, ord.StoreID, findingStartedAt)
	}
}

// ProcessBehaviorTimeoutPenalties applies behavior score deductions for orders stuck in specific statuses.
// Deductions are recorded once per order per behavior code.
func (o *OrderUsecaseImpl) ProcessBehaviorTimeoutPenalties(ctx context.Context) {
	if o.behaviorScoreUC == nil {
		return
	}
	statuses := []types.OrderStatusType{
		types.OrderStatusTypePreparing,
		types.OrderStatusTypePickingUp,
		types.OrderStatusTypeDelivering,
	}
	orders, err := o.orderRepo.FindActiveOrdersInStatuses(ctx, statuses)
	if err != nil {
		slog.Warn("ProcessBehaviorTimeoutPenalties: failed to load candidate orders", "error", err)
		return
	}
	now := time.Now()
	riderActiveOrderCountCache := make(map[int64]int64)

	for _, order := range orders {
		if order == nil {
			continue
		}
		switch order.Status {
		case types.OrderStatusTypePreparing:
			o.processPreparingTimeoutPenalty(ctx, order, now)
		case types.OrderStatusTypePickingUp:
			o.processPickingUpTimeoutPenalty(ctx, order, now, riderActiveOrderCountCache)
		case types.OrderStatusTypeDelivering:
			o.processDeliveringTimeoutPenalty(ctx, order, now, riderActiveOrderCountCache)
		}
	}
}

func (o *OrderUsecaseImpl) processPreparingTimeoutPenalty(ctx context.Context, order *entity.Order, now time.Time) {
	if now.Sub(order.UpdatedAt) <= 40*time.Minute {
		return
	}
	var eventCode string
	switch order.OrderType {
	case types.TransportTypeDelivery:
		eventCode = types.BehaviorEventCodeStoreRiderWaitReadyTimeout
	case types.TransportTypePickup:
		eventCode = types.BehaviorEventCodeStoreCustomerWaitPickupTimeout
	default:
		return
	}
	orderID := order.OrderID
	storeID := order.StoreID
	o.recordTimeoutPenaltyOnce(ctx, orderID, eventCode, &usecase.RecordBehaviorScoreInput{
		EventCode:     eventCode,
		OrderID:       &orderID,
		TargetStoreID: &storeID,
	})
}

func (o *OrderUsecaseImpl) processPickingUpTimeoutPenalty(ctx context.Context, order *entity.Order, now time.Time, riderActiveOrderCountCache map[int64]int64) {
	if order.OrderType == types.TransportTypeDelivery {
		if order.RiderID == nil {
			return
		}
		activeCount, ok := riderActiveOrderCountCache[*order.RiderID]
		if !ok {
			var err error
			activeCount, err = o.orderRepo.CountActiveOrdersByRiderID(ctx, *order.RiderID)
			if err != nil {
				slog.Warn("ProcessBehaviorTimeoutPenalties: failed to count active orders by rider", "rider_id", *order.RiderID, "error", err)
				return
			}
			if activeCount < 1 {
				activeCount = 1
			}
			riderActiveOrderCountCache[*order.RiderID] = activeCount
		}
		threshold := time.Duration(activeCount) * 30 * time.Minute
		if now.Sub(order.UpdatedAt) <= threshold {
			return
		}
		orderID := order.OrderID
		riderID := *order.RiderID
		o.recordTimeoutPenaltyOnce(ctx, orderID, types.BehaviorEventCodeRiderPickupLate, &usecase.RecordBehaviorScoreInput{
			EventCode:     types.BehaviorEventCodeRiderPickupLate,
			OrderID:       &orderID,
			TargetRiderID: &riderID,
		})
		return
	}

	if order.OrderType == types.TransportTypePickup {
		if now.Sub(order.UpdatedAt) <= 50*time.Minute {
			return
		}
		orderID := order.OrderID
		profileID := order.ProfileID
		o.recordTimeoutPenaltyOnce(ctx, orderID, types.BehaviorEventCodeCustomerPickupLate, &usecase.RecordBehaviorScoreInput{
			EventCode:       types.BehaviorEventCodeCustomerPickupLate,
			OrderID:         &orderID,
			TargetProfileID: &profileID,
		})
	}
}

func (o *OrderUsecaseImpl) processDeliveringTimeoutPenalty(ctx context.Context, order *entity.Order, now time.Time, riderActiveOrderCountCache map[int64]int64) {
	if order.OrderType != types.TransportTypeDelivery || order.RiderID == nil {
		return
	}
	activeCount, ok := riderActiveOrderCountCache[*order.RiderID]
	if !ok {
		var err error
		activeCount, err = o.orderRepo.CountActiveOrdersByRiderID(ctx, *order.RiderID)
		if err != nil {
			slog.Warn("ProcessBehaviorTimeoutPenalties: failed to count active orders by rider", "rider_id", *order.RiderID, "error", err)
			return
		}
		if activeCount < 1 {
			activeCount = 1
		}
		riderActiveOrderCountCache[*order.RiderID] = activeCount
	}
	threshold := time.Duration(activeCount) * 45 * time.Minute
	if now.Sub(order.UpdatedAt) <= threshold {
		return
	}
	orderID := order.OrderID
	riderID := *order.RiderID
	o.recordTimeoutPenaltyOnce(ctx, orderID, types.BehaviorEventCodeRiderDeliveryLate, &usecase.RecordBehaviorScoreInput{
		EventCode:     types.BehaviorEventCodeRiderDeliveryLate,
		OrderID:       &orderID,
		TargetRiderID: &riderID,
	})
}

func (o *OrderUsecaseImpl) recordTimeoutPenaltyOnce(ctx context.Context, orderID int64, eventCode string, input *usecase.RecordBehaviorScoreInput) {
	exists, err := o.behaviorScoreUC.ExistsEventByOrderAndCode(ctx, orderID, eventCode)
	if err != nil {
		slog.Warn("ProcessBehaviorTimeoutPenalties: failed to check existing behavior event", "order_id", orderID, "event_code", eventCode, "error", err)
		return
	}
	if exists {
		return
	}
	if err := o.behaviorScoreUC.RecordEvent(ctx, input); err != nil {
		slog.Warn("ProcessBehaviorTimeoutPenalties: failed to record behavior timeout penalty", "order_id", orderID, "event_code", eventCode, "error", err)
	}
}

// convertOrderToStatusResponse converts order entity to OrderStatusResponse
func (o *OrderUsecaseImpl) convertOrderToStatusResponse(order *entity.Order) *model.OrderStatusResponse {
	storeInfo := model.StoreInfoResponse{
		StoreID:     order.StoreID,
		StoreName:   order.SnapshotStoreName,
		PhoneNumber: order.SnapshotStorePhoneNumber,
		Address:     order.SnapshotStoreAddress,
	}

	customerInfo := model.CustomerInfoResponse{
		CustomerID:          order.ProfileID,
		CustomerFullName:    order.SnapshotCustomerName,
		CustomerPhoneNumber: order.SnapshotCustomerPhoneNumber,
		ShippingAddress:     &order.SnapshotCustomerAddress,
		ShippingAddressName: order.SnapshotCustomerAddressName,
		ShippingAddressNote: order.SnapshotAddressNote,
	}

	riderInfo := buildRiderInfoResponse(order.Rider)

	return &model.OrderStatusResponse{
		OrderID:      order.OrderID,
		Status:       order.Status,
		StoreInfo:    storeInfo,
		RiderInfo:    riderInfo,
		CustomerInfo: customerInfo,
	}
}

// --- pick up ---
// waiting store accept order (store) -> waiting store cooking (store) -> cooking success (store) -> waiting user pick up (user)-> success

// delivery
// waiting store accept order (store) -> waiting rider accept order (rider) -> waiting store cooking (store) -> waiting rider come to store (rider) -> waiting rider bring to user (rider) -> arrived -> completed (rider) -> success

func canUpdateOrderStatus(
	role string,
	order *entity.Order,
	next types.OrderStatusType,
) bool {

	// --- Everyone can cancel ---
	if next == types.OrderStatusTypeCanceled {
		// prevent duplicate cancel or cancel after completed
		return order.Status != types.OrderStatusTypeCompleted &&
			order.Status != types.OrderStatusTypeCanceled
	}

	switch role {

	case constants.RoleUser:
		if order.OrderType == types.TransportTypePickup {
			return order.Status == types.OrderStatusTypePickingUp &&
				next == types.OrderStatusTypeCompleted
		}
		return false

	case constants.RoleStore:
		if order.OrderType == types.TransportTypeDelivery {
			switch order.Status {
			case types.OrderStatusTypePending:
				return next == types.OrderStatusTypeFinding
			case types.OrderStatusTypeFinding:
				return next == types.OrderStatusTypePreparing
			}
		}

		switch order.Status {
		case types.OrderStatusTypePending:
			return next == types.OrderStatusTypePreparing
		case types.OrderStatusTypePreparing:
			return next == types.OrderStatusTypePickingUp
		}

	case constants.RoleRider:
		// Rider status changes apply only to delivery orders; only the rider assigned to this order gets RoleRider (enforced when resolving roles above).
		if order.OrderType != types.TransportTypeDelivery {
			return false
		}
		switch order.Status {
		case types.OrderStatusTypeFinding:
			// rider accepts order: allow staying in finding (no-op) or moving to preparing
			// In both cases, rider_id assignment is handled earlier in UpdateOrderStatus.
			return next == types.OrderStatusTypeFinding || next == types.OrderStatusTypePreparing
		case types.OrderStatusTypePreparing:
			return next == types.OrderStatusTypeDelivering
		case types.OrderStatusTypePickingUp:
			// only assigned rider can change picking_up -> delivering
			return order.RiderID != nil && next == types.OrderStatusTypeDelivering
		case types.OrderStatusTypeDelivering:
			// only assigned rider can change delivering -> arrived
			return order.RiderID != nil && next == types.OrderStatusTypeArrived
		case types.OrderStatusTypeArrived:
			return order.RiderID != nil && next == types.OrderStatusTypeCompleted
		}
	}

	return false
}

func (o *OrderUsecaseImpl) resolveOrderHistoryListScope(ctx context.Context, viewType string) (repository.OrderHistoryListScope, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return repository.OrderHistoryListScope{}, err
	}
	t := strings.TrimSpace(strings.ToLower(viewType))
	switch t {
	case "":
		return repository.OrderHistoryListScope{
			Kind:      repository.OrderHistoryScopeCustomer,
			ProfileID: profileID,
		}, nil
	case "admin":
		for _, role := range utils.GetRolesFromContext(ctx) {
			if role == constants.RoleAdmin {
				return repository.OrderHistoryListScope{Kind: repository.OrderHistoryScopeAdmin}, nil
			}
		}
		return repository.OrderHistoryListScope{}, exceptions.NewForbiddenError(constants.MsgForbidden)
	case "rider":
		rider, err := o.riderRepo.FindByProfileID(ctx, profileID)
		if err != nil {
			return repository.OrderHistoryListScope{}, exceptions.NewInternalServerError(constants.MsgInternalError)
		}
		if rider == nil {
			return repository.OrderHistoryListScope{}, exceptions.NewForbiddenError(constants.MsgForbidden)
		}
		return repository.OrderHistoryListScope{
			Kind:    repository.OrderHistoryScopeRider,
			RiderID: rider.RiderID,
		}, nil
	case "store":
		store, err := o.storeRepo.FindStoreByProfileID(ctx, profileID)
		if err != nil {
			return repository.OrderHistoryListScope{}, exceptions.NewInternalServerError(constants.MsgInternalError)
		}
		if store == nil {
			return repository.OrderHistoryListScope{}, exceptions.NewForbiddenError(constants.MsgForbidden)
		}
		return repository.OrderHistoryListScope{
			Kind:    repository.OrderHistoryScopeStore,
			StoreID: store.StoreID,
		}, nil
	default:
		return repository.OrderHistoryListScope{}, exceptions.NewBadRequestError(constants.MsgInvalidInput)
	}
}

// FindOrderHistoryPagination implements usecase.OrderUsecase.
func (o *OrderUsecaseImpl) FindOrderHistoryPagination(ctx context.Context, req *model.FindOrderHistoryPaginationRequest) (*model.FindOrderHistoryPaginationResponse, error) {
	scope, err := o.resolveOrderHistoryListScope(ctx, req.HistoryViewType)
	if err != nil {
		return nil, err
	}

	var orders []*entity.Order
	var totalCount int64

	// Execute pagination based on type
	if req.IsOffsetPagination() {
		orders, totalCount, err = o.orderRepo.FindOrderHistoryWithOffsetPagination(ctx, req.GetOffsetOptions(), req.IncludeDetail, scope)
	} else {
		return nil, exceptions.NewBadRequestError("Invalid pagination type")
	}

	if err != nil {
		slog.Error("Error finding orders with pagination", "error", err)
		return nil, exceptions.NewInternalServerError(constants.MsgInternalError)
	}

	// Convert entities to response models
	orderResponses := make([]model.OrderHistoryResponse, len(orders))
	for i, order := range orders {
		// Get transport price, default to 0 if nil
		transportPrice := 0.0
		if order.TransportPrice != nil {
			transportPrice = *order.TransportPrice
		}

		resp := model.OrderHistoryResponse{
			OrderID:        order.OrderID,
			OrderedAt:      order.CreatedAt.Format("2006-01-02 15:04:05"),
			StoreName:      order.SnapshotStoreName,
			OrderType:      order.OrderType,
			TotalPrice:     order.TotalPrice,
			Status:         order.Status,
			TransportPrice: transportPrice,
			ShippingInfo:   order.SnapshotCustomerName,
		}
		if req.IncludeDetail {
			resp.StoreInfo = &model.StoreInfoResponse{
				StoreID:     order.StoreID,
				StoreName:   order.SnapshotStoreName,
				PhoneNumber: order.SnapshotStorePhoneNumber,
				Address:     order.SnapshotStoreAddress,
			}
			resp.CustomerInfo = &model.CustomerInfoResponse{
				CustomerID:          order.ProfileID,
				CustomerFullName:    order.SnapshotCustomerName,
				CustomerPhoneNumber: order.SnapshotCustomerPhoneNumber,
				ShippingAddress:     &order.SnapshotCustomerAddress,
				ShippingAddressName: order.SnapshotCustomerAddressName,
				ShippingAddressNote: order.SnapshotAddressNote,
			}
			resp.RiderInfo = buildRiderInfoResponse(order.Rider)
		}
		orderResponses[i] = resp
	}

	// Create response with universal pagination
	response := &model.FindOrderHistoryPaginationResponse{
		OrderHistories: orderResponses,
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

// FindOrderDetail implements usecase.OrderUsecase.
func (o *OrderUsecaseImpl) FindOrderDetail(ctx context.Context, orderID int64, detailType string) (*model.OrderHistoryDetailReponse, error) {
	// check profileId - orderID
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	order, err := o.orderRepo.FindOrderByID(ctx, orderID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgOrderCannotFound)
	}
	if order == nil {
		return nil, exceptions.NewInternalServerError(constants.MsgOrderNotFound)
	}

	// Check if user has permission to view this order (admin, customer, store owner, or rider)
	hasPermission := false

	// Check if user is admin
	isAdminCaller := false
	roles := utils.GetRolesFromContext(ctx)
	for _, role := range roles {
		if role == constants.RoleAdmin {
			hasPermission = true
			isAdminCaller = true
			break
		}
	}

	// Check if user is the customer
	if !hasPermission && order.ProfileID == profileID {
		hasPermission = true
	}

	// Check if user is the store owner
	if !hasPermission {
		store, err := o.storeRepo.FindStoreByStoreID(ctx, order.StoreID)
		if err == nil && store != nil && store.ProfileID == profileID {
			hasPermission = true
		}
	}

	// Check if user is the rider (for delivery orders)
	if !hasPermission && order.OrderType == types.TransportTypeDelivery && order.RiderID != nil {
		rider, err := o.riderRepo.FindByID(ctx, *order.RiderID)
		if err == nil && rider != nil && rider.ProfileID == profileID {
			hasPermission = true
		}
	}

	if !hasPermission {
		return nil, exceptions.NewForbiddenError(constants.MsgOrderPermissionFailed)
	}

	// Use convertOrderToDetailResponse to avoid code duplication
	orderDetail := o.convertOrderToDetailResponse(order)
	// For admin detail view (type=admin), explicitly keep rider info populated when rider is assigned.
	if strings.EqualFold(strings.TrimSpace(detailType), "admin") && isAdminCaller && orderDetail.RiderInfo == nil {
		orderDetail.RiderInfo = buildRiderInfoResponse(order.Rider)
	}
	o.mergeRiderLocationIntoDetail(orderDetail, order.OrderID)
	return orderDetail, nil
}

// JoinOrderRoom handles joining an order room for WebSocket communication
func (o *OrderUsecaseImpl) JoinOrderRoom(ctx context.Context, socketID string, orderID int64) error {
	// Get profile ID from context
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	// Find order
	order, err := o.orderRepo.FindOrderByID(ctx, orderID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgOrderCannotFound)
	}
	if order == nil {
		return exceptions.NewNotFoundError(constants.MsgOrderNotFound)
	}

	// Determine user's roles for this order
	roles := make([]string, 0)

	// Check if user is the customer
	if order.ProfileID == profileID {
		roles = append(roles, constants.RoleUser)
	}

	// Check if user is the store owner
	store, err := o.storeRepo.FindStoreByStoreID(ctx, order.StoreID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	if store != nil && store.ProfileID == profileID {
		roles = append(roles, constants.RoleStore)
	}

	// Check if user is the rider (for delivery orders)
	if order.OrderType == types.TransportTypeDelivery && order.RiderID != nil {
		rider, err := o.riderRepo.FindByID(ctx, *order.RiderID)
		if err != nil {
			return exceptions.NewInternalServerError(constants.MsgInternalServerError)
		}
		if rider != nil && rider.ProfileID == profileID {
			roles = append(roles, constants.RoleRider)
		}
	}

	// TODO: Check if user is admin (if needed)
	// For now, we allow joining if user has at least one role related to the order

	if len(roles) == 0 {
		return exceptions.NewForbiddenError("You do not have permission to join this order room")
	}

	// Get roles from wsService if available (for socket-specific roles)
	socketRoles, _ := o.wsService.GetSocketRoles(socketID)
	if len(socketRoles) > 0 {
		// Merge socket roles with order-related roles
		roleMap := make(map[string]bool)
		for _, role := range roles {
			roleMap[role] = true
		}
		for _, role := range socketRoles {
			if !roleMap[role] {
				roles = append(roles, role)
			}
		}
	}

	// Join order room via WebSocket service
	if o.wsService == nil {
		return exceptions.NewInternalServerError("WebSocket service is not available")
	}

	err = o.wsService.JoinOrderRoom(socketID, orderID, profileID, roles)
	if err != nil {
		return exceptions.NewInternalServerError("Failed to join order room")
	}

	return nil
}

// LeaveOrderRoom handles leaving an order room for WebSocket communication
func (o *OrderUsecaseImpl) LeaveOrderRoom(ctx context.Context, socketID string, orderID int64) error {
	// Get profile ID from context
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	// Find order to validate it exists
	order, err := o.orderRepo.FindOrderByID(ctx, orderID)
	if err != nil {
		return exceptions.NewInternalServerError(constants.MsgOrderCannotFound)
	}
	if order == nil {
		return exceptions.NewNotFoundError(constants.MsgOrderNotFound)
	}

	// Validate user has permission (same logic as JoinOrderRoom)
	hasPermission := false

	// Check if user is the customer
	if order.ProfileID == profileID {
		hasPermission = true
	}

	// Check if user is the store owner
	if !hasPermission {
		store, err := o.storeRepo.FindStoreByStoreID(ctx, order.StoreID)
		if err == nil && store != nil && store.ProfileID == profileID {
			hasPermission = true
		}
	}

	// Check if user is the rider (for delivery orders)
	if !hasPermission && order.OrderType == types.TransportTypeDelivery && order.RiderID != nil {
		rider, err := o.riderRepo.FindByID(ctx, *order.RiderID)
		if err == nil && rider != nil && rider.ProfileID == profileID {
			hasPermission = true
		}
	}

	if !hasPermission {
		return exceptions.NewForbiddenError("You do not have permission to leave this order room")
	}

	// Leave order room via WebSocket service
	if o.wsService == nil {
		return exceptions.NewInternalServerError("WebSocket service is not available")
	}

	err = o.wsService.LeaveOrderRoom(socketID, orderID)
	if err != nil {
		return exceptions.NewInternalServerError("Failed to leave order room")
	}

	return nil
}

// GetActiveOrders gets active orders (not completed or canceled) for the current user
func (o *OrderUsecaseImpl) GetActiveOrders(ctx context.Context) ([]*model.OrderStatusResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	orders, err := o.orderRepo.FindActiveOrdersByProfileID(ctx, profileID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgOrderCannotFound)
	}

	// Convert to OrderStatusResponse
	responses := make([]*model.OrderStatusResponse, len(orders))
	for i, order := range orders {
		storeInfo := model.StoreInfoResponse{
			StoreID:     order.StoreID,
			StoreName:   order.SnapshotStoreName,
			PhoneNumber: order.SnapshotStorePhoneNumber,
			Address:     order.SnapshotStoreAddress,
		}

		customerInfo := model.CustomerInfoResponse{
			CustomerID:          order.ProfileID,
			CustomerFullName:    order.SnapshotCustomerName,
			CustomerPhoneNumber: order.SnapshotCustomerPhoneNumber,
			ShippingAddress:     &order.SnapshotCustomerAddress,
			ShippingAddressName: order.SnapshotCustomerAddressName,
			ShippingAddressNote: order.SnapshotAddressNote,
		}

		riderInfo := buildRiderInfoResponse(order.Rider)

		responses[i] = &model.OrderStatusResponse{
			OrderID:      order.OrderID,
			Status:       order.Status,
			StoreInfo:    storeInfo,
			RiderInfo:    riderInfo,
			CustomerInfo: customerInfo,
		}
	}

	return responses, nil
}

// ListOrderBehaviorEvents implements usecase.OrderUsecase.
func (o *OrderUsecaseImpl) ListOrderBehaviorEvents(ctx context.Context, orderID int64) ([]model.OrderBehaviorEventResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	order, err := o.orderRepo.FindOrderByID(ctx, orderID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	if order == nil {
		return nil, exceptions.NewNotFoundError(constants.MsgOrderNotFound)
	}
	if !o.profileCanViewOrder(ctx, order, profileID) {
		return nil, exceptions.NewForbiddenError(constants.MsgOrderBehaviorEventsPermissionFailed)
	}
	events, err := o.behaviorScoreUC.ListEventsByOrderID(ctx, orderID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	out := make([]model.OrderBehaviorEventResponse, 0, len(events))
	for _, e := range events {
		out = append(out, model.OrderBehaviorEventResponse{
			BehaviorScoreEventID: e.BehaviorScoreEventID,
			EventCode:            e.EventCode,
			EventTitle:           types.GetBehaviorEventTitle(e.EventCode),
			EventDescription:     types.GetBehaviorEventDescription(e.EventCode),
			ScoreDelta:           e.ScoreDelta,
			Comment:              e.Comment,
			CreatedAt:            e.CreatedAt,
		})
	}
	return out, nil
}

// ListCancelBehaviorOptions implements usecase.OrderUsecase.
func (o *OrderUsecaseImpl) ListCancelBehaviorOptions(ctx context.Context, orderID int64, participantType string) ([]model.OrderBehaviorOptionResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	pt, err := normalizeParticipantTypeCancel(participantType)
	if err != nil {
		return nil, exceptions.NewBadRequestError(constants.MsgOrderBehaviorOptionsTypeInvalid)
	}
	order, err := o.orderRepo.FindOrderByID(ctx, orderID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	if order == nil {
		return nil, exceptions.NewNotFoundError(constants.MsgOrderNotFound)
	}
	if !o.profileCanViewOrder(ctx, order, profileID) {
		return nil, exceptions.NewForbiddenError(constants.MsgOrderBehaviorEventsPermissionFailed)
	}
	cancelRoles, err := o.resolveParticipantRolesForCancel(ctx, order, profileID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	if !slices.Contains(cancelRoles, pt) {
		return nil, exceptions.NewForbiddenError(constants.MsgOrderBehaviorOptionsParticipantMismatch)
	}
	if order.Status == types.OrderStatusTypeCompleted || order.Status == types.OrderStatusTypeCanceled {
		return []model.OrderBehaviorOptionResponse{}, nil
	}
	hasRider := order.RiderID != nil
	specs := lookupCancelBehaviorOptions(order.OrderType, pt, order.Status, hasRider)
	out := make([]model.OrderBehaviorOptionResponse, 0, len(specs))
	for _, s := range specs {
		out = append(out, buildOrderBehaviorOptionResponse(s.Code, pt, s.RequiresAssignedRider))
	}
	return out, nil
}

// ListReportBehaviorOptions implements usecase.OrderUsecase.
func (o *OrderUsecaseImpl) ListReportBehaviorOptions(ctx context.Context, orderID int64, participantType string) ([]model.OrderBehaviorOptionResponse, error) {
	profileID, err := utils.GetProfileIDFromContext(ctx)
	if err != nil {
		return nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}
	pt, err := normalizeParticipantTypeReport(participantType)
	if err != nil {
		return nil, exceptions.NewBadRequestError(constants.MsgOrderBehaviorReportOptionsTypeInvalid)
	}
	order, err := o.orderRepo.FindOrderByID(ctx, orderID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	if order == nil {
		return nil, exceptions.NewNotFoundError(constants.MsgOrderNotFound)
	}
	if !o.profileCanViewOrder(ctx, order, profileID) {
		return nil, exceptions.NewForbiddenError(constants.MsgOrderBehaviorEventsPermissionFailed)
	}
	if order.Status == types.OrderStatusTypeCanceled {
		return nil, exceptions.NewBadRequestError(constants.MsgOrderBehaviorReportBadStatus)
	}
	isCustomer := order.ProfileID == profileID
	isStore := false
	store, err := o.storeRepo.FindStoreByStoreID(ctx, order.StoreID)
	if err != nil {
		return nil, exceptions.NewInternalServerError(constants.MsgInternalServerError)
	}
	if store != nil && store.ProfileID == profileID {
		isStore = true
	}
	switch pt {
	case constants.RoleUser:
		if !isCustomer {
			return nil, exceptions.NewForbiddenError(constants.MsgOrderBehaviorOptionsParticipantMismatch)
		}
	case constants.RoleStore:
		if !isStore {
			return nil, exceptions.NewForbiddenError(constants.MsgOrderBehaviorOptionsParticipantMismatch)
		}
	}
	out := make([]model.OrderBehaviorOptionResponse, 0)
	switch pt {
	case constants.RoleUser:
		out = append(out, buildOrderBehaviorOptionResponse(types.BehaviorEventCodeStoreCustomerWrongOrMissing, constants.RoleUser, false))
		if order.OrderType == types.TransportTypeDelivery &&
			order.Status == types.OrderStatusTypeDelivering &&
			order.RiderID != nil {
			out = append(out, buildOrderBehaviorOptionResponse(types.BehaviorEventCodeRiderDeliveryLateOrNoShow, constants.RoleUser, true))
		}
	case constants.RoleStore:
		if order.OrderType == types.TransportTypeDelivery &&
			order.Status == types.OrderStatusTypePickingUp &&
			order.RiderID != nil {
			out = append(out, buildOrderBehaviorOptionResponse(types.BehaviorEventCodeRiderStoreNoContactOrNoShow, constants.RoleStore, true))
		}
	}
	return out, nil
}

func normalizeParticipantTypeCancel(s string) (string, error) {
	t := strings.ToLower(strings.TrimSpace(s))
	if t == "" {
		return "", errInvalidParticipantTypeForCancel
	}
	switch t {
	case constants.RoleStore, constants.RoleRider:
		return t, nil
	default:
		return "", errInvalidParticipantTypeForCancel
	}
}

func normalizeParticipantTypeReport(s string) (string, error) {
	t := strings.ToLower(strings.TrimSpace(s))
	if t == "" {
		return "", errInvalidParticipantTypeForReport
	}
	switch t {
	case constants.RoleUser, constants.RoleStore:
		return t, nil
	default:
		return "", errInvalidParticipantTypeForReport
	}
}

func buildOrderBehaviorOptionResponse(code, actorRole string, requiresAssignedRider bool) model.OrderBehaviorOptionResponse {
	cfg := types.GetBehaviorEventConfig(code)
	target := ""
	if cfg != nil {
		target = string(cfg.TargetRole)
	}
	desc := types.GetBehaviorEventDescription(code)
	return model.OrderBehaviorOptionResponse{
		Code:                  code,
		Title:                 types.GetBehaviorEventTitle(code),
		Description:           desc,
		ActorRole:             actorRole,
		TargetRole:            target,
		RequiresAssignedRider: requiresAssignedRider,
	}
}

func (o *OrderUsecaseImpl) profileCanViewOrder(ctx context.Context, order *entity.Order, profileID uuid.UUID) bool {
	roles := utils.GetRolesFromContext(ctx)
	for _, role := range roles {
		if role == constants.RoleAdmin {
			return true
		}
	}
	if order.ProfileID == profileID {
		return true
	}
	store, err := o.storeRepo.FindStoreByStoreID(ctx, order.StoreID)
	if err == nil && store != nil && store.ProfileID == profileID {
		return true
	}
	if order.OrderType == types.TransportTypeDelivery && order.RiderID != nil {
		rider, err := o.riderRepo.FindByID(ctx, *order.RiderID)
		if err == nil && rider != nil && rider.ProfileID == profileID {
			return true
		}
	}
	return false
}

var (
	errInvalidBehaviorEventCode        = errors.New("invalid behavior event code")
	errCancelBehaviorOrderMismatch     = errors.New("behavior code does not match order type or rider assignment")
	errBehaviorCommentTooLong          = errors.New("behavior comment too long")
	errInvalidParticipantTypeForCancel = errors.New("invalid participant type for cancel options")
	errInvalidParticipantTypeForReport = errors.New("invalid participant type for report options")
)

func validateOptionalBehaviorComment(c *string) (*string, error) {
	if c == nil {
		return nil, nil
	}
	s := strings.TrimSpace(*c)
	if s == "" {
		return nil, nil
	}
	if utf8.RuneCountInString(s) > constants.MaxOrderBehaviorCommentRunes {
		return nil, errBehaviorCommentTooLong
	}
	return &s, nil
}

func buildRecordBehaviorInputFromOrder(order *entity.Order, eventCode string) (*usecase.RecordBehaviorScoreInput, error) {
	cfg := types.GetBehaviorEventConfig(eventCode)
	if cfg == nil {
		return nil, errInvalidBehaviorEventCode
	}
	orderID := order.OrderID
	in := &usecase.RecordBehaviorScoreInput{
		EventCode: eventCode,
		OrderID:   &orderID,
	}
	switch cfg.TargetRole {
	case types.RoleTypeUser:
		pid := order.ProfileID
		in.TargetProfileID = &pid
	case types.RoleTypeStore:
		sid := order.StoreID
		in.TargetStoreID = &sid
	case types.RoleTypeRider:
		if order.RiderID == nil {
			return nil, errCancelBehaviorOrderMismatch
		}
		rid := *order.RiderID
		in.TargetRiderID = &rid
	default:
		return nil, errInvalidBehaviorEventCode
	}
	return in, nil
}

func normalizeBehaviorEventCode(code string) string {
	return strings.TrimSpace(code)
}
