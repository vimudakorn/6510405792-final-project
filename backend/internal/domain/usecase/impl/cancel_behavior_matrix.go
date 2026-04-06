package usecase

import (
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

// cancelBehaviorCellKey selects one cell in the cancel-behavior options matrix (order_type × actor role × status).
type cancelBehaviorCellKey struct {
	OrderType types.TransportType
	Role      string
	Status    types.OrderStatusType
}

// cancelBehaviorOptionSpec is one selectable behavior_event_code for PATCH cancel / GET options.
type cancelBehaviorOptionSpec struct {
	Code                  string
	RequiresAssignedRider bool
}

func cellKey(ot types.TransportType, role string, st types.OrderStatusType) cancelBehaviorCellKey {
	return cancelBehaviorCellKey{OrderType: ot, Role: role, Status: st}
}

// cancelBehaviorMatrix is the single source of truth for store|rider cancel behavior codes by order type and status.
// completed/canceled are handled before lookup (empty list). Pickup × rider cells are empty by design.
var cancelBehaviorMatrix = map[cancelBehaviorCellKey][]cancelBehaviorOptionSpec{
	// --- store + delivery ---
	cellKey(types.TransportTypeDelivery, constants.RoleStore, types.OrderStatusTypePending): {},
	cellKey(types.TransportTypeDelivery, constants.RoleStore, types.OrderStatusTypeFinding): {
		{Code: types.BehaviorEventCodeUserStoreNoContact, RequiresAssignedRider: false},
	},
	cellKey(types.TransportTypeDelivery, constants.RoleStore, types.OrderStatusTypePreparing): {
		{Code: types.BehaviorEventCodeUserStoreNoContact, RequiresAssignedRider: true},
		{Code: types.BehaviorEventCodeStoreDeliveryRiderNoContact, RequiresAssignedRider: true},
	},
	cellKey(types.TransportTypeDelivery, constants.RoleStore, types.OrderStatusTypePickingUp): {
		{Code: types.BehaviorEventCodeRiderStoreNoContactOrNoShow, RequiresAssignedRider: true},
		{Code: types.BehaviorEventCodeRiderStoreNoPay, RequiresAssignedRider: true},
	},
	cellKey(types.TransportTypeDelivery, constants.RoleStore, types.OrderStatusTypeDelivering): {
		{Code: types.BehaviorEventCodeUserStoreDeliveryNoPay, RequiresAssignedRider: true},
		{Code: types.BehaviorEventCodeRiderStoreNoPay, RequiresAssignedRider: true},
	},
	cellKey(types.TransportTypeDelivery, constants.RoleStore, types.OrderStatusTypeArrived): {
		{Code: types.BehaviorEventCodeUserStoreDeliveryNoPay, RequiresAssignedRider: true},
		{Code: types.BehaviorEventCodeRiderStoreNoPay, RequiresAssignedRider: true},
	},
	// --- store + pickup ---
	cellKey(types.TransportTypePickup, constants.RoleStore, types.OrderStatusTypePending): {
		{Code: types.BehaviorEventCodeUserStoreNoContact, RequiresAssignedRider: false},
	},
	cellKey(types.TransportTypePickup, constants.RoleStore, types.OrderStatusTypeFinding): {},
	cellKey(types.TransportTypePickup, constants.RoleStore, types.OrderStatusTypePreparing): {
		{Code: types.BehaviorEventCodeUserStoreNoContact, RequiresAssignedRider: false},
	},
	cellKey(types.TransportTypePickup, constants.RoleStore, types.OrderStatusTypePickingUp): {
		{Code: types.BehaviorEventCodeUserStorePickupNoShow, RequiresAssignedRider: false},
		{Code: types.BehaviorEventCodeUserStoreNoContact, RequiresAssignedRider: false},
		{Code: types.BehaviorEventCodeUserRiderDeliveryNoPay, RequiresAssignedRider: false},
	},
	cellKey(types.TransportTypePickup, constants.RoleStore, types.OrderStatusTypeDelivering): {},
	cellKey(types.TransportTypePickup, constants.RoleStore, types.OrderStatusTypeArrived):    {},
	// --- rider + delivery ---
	cellKey(types.TransportTypeDelivery, constants.RoleRider, types.OrderStatusTypePending): {},
	cellKey(types.TransportTypeDelivery, constants.RoleRider, types.OrderStatusTypeFinding): {},
	cellKey(types.TransportTypeDelivery, constants.RoleRider, types.OrderStatusTypePreparing): {
		{Code: types.BehaviorEventCodeUserRiderDeliveryNoContact, RequiresAssignedRider: false},
		{Code: types.BehaviorEventCodeStoreRiderNoContact, RequiresAssignedRider: false},
	},
	cellKey(types.TransportTypeDelivery, constants.RoleRider, types.OrderStatusTypePickingUp): {
		{Code: types.BehaviorEventCodeUserRiderDeliveryNoContact, RequiresAssignedRider: false},
		{Code: types.BehaviorEventCodeStoreRiderNoContact, RequiresAssignedRider: false},
	},
	cellKey(types.TransportTypeDelivery, constants.RoleRider, types.OrderStatusTypeDelivering): {
		{Code: types.BehaviorEventCodeUserRiderDeliveryNoContact, RequiresAssignedRider: false},
	},
	cellKey(types.TransportTypeDelivery, constants.RoleRider, types.OrderStatusTypeArrived): {
		{Code: types.BehaviorEventCodeUserRiderDeliveryNoContact, RequiresAssignedRider: false},
		{Code: types.BehaviorEventCodeUserRiderDeliveryNoPay, RequiresAssignedRider: false},
	},
	// pickup × rider: intentionally empty (no rows)
}

// lookupCancelBehaviorOptions returns specs for GET cancel options; drops entries that need an assigned rider when none.
func lookupCancelBehaviorOptions(orderType types.TransportType, role string, status types.OrderStatusType, hasAssignedRider bool) []cancelBehaviorOptionSpec {
	specs, ok := cancelBehaviorMatrix[cellKey(orderType, role, status)]
	if !ok || len(specs) == 0 {
		return nil
	}
	out := make([]cancelBehaviorOptionSpec, 0, len(specs))
	for _, s := range specs {
		if s.RequiresAssignedRider && !hasAssignedRider {
			continue
		}
		out = append(out, s)
	}
	return out
}

// isCancelBehaviorCodeAllowed returns true if code is listed for the cell and rider requirement is satisfied.
func isCancelBehaviorCodeAllowed(orderType types.TransportType, role string, status types.OrderStatusType, code string, hasAssignedRider bool) bool {
	specs, ok := cancelBehaviorMatrix[cellKey(orderType, role, status)]
	if !ok {
		return false
	}
	for _, s := range specs {
		if s.Code != code {
			continue
		}
		if s.RequiresAssignedRider && !hasAssignedRider {
			return false
		}
		return true
	}
	return false
}

// cancelBehaviorActorRole returns which participant role may send this code on cancel (must match JWT cancel role).
func cancelBehaviorActorRole(code string) (role string, ok bool) {
	for key, specs := range cancelBehaviorMatrix {
		for _, s := range specs {
			if s.Code == code {
				return key.Role, true
			}
		}
	}
	return "", false
}
