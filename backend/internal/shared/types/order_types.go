package types

import "strings"

type PaymentType string
type TransportType string
type OrderStatusType string

const (
	PaymentTypeCash      PaymentType = "cash"
	PaymentTypePromptPay PaymentType = "promptpay"
)

const (
	TransportTypeDelivery TransportType = "delivery"
	TransportTypePickup   TransportType = "pickup"
)

// AllTransportTypes returns all valid transport type values
func AllTransportTypes() []string {
	return []string{
		string(TransportTypeDelivery),
		string(TransportTypePickup),
	}
}

// IsValid checks if the transport type is valid
func (t TransportType) IsValid() bool {
	for _, valid := range AllTransportTypes() {
		if strings.EqualFold(string(t), valid) {
			return true
		}
	}
	return false
}

const (
	OrderStatusTypePending    OrderStatusType = "pending"    // awaiting store confirmation
	OrderStatusTypeFinding    OrderStatusType = "finding"    // finding rider
	OrderStatusTypePreparing  OrderStatusType = "preparing"  // preparing items
	OrderStatusTypePickingUp  OrderStatusType = "picking_up" // ready for pickup
	OrderStatusTypeDelivering OrderStatusType = "delivering" // delivering
	OrderStatusTypeArrived    OrderStatusType = "arrived"    // arrived
	OrderStatusTypeCompleted  OrderStatusType = "completed"  // completed
	OrderStatusTypeCanceled   OrderStatusType = "canceled"   // canceled
)

// AllPaymentTypes returns all valid payment type values
func AllPaymentTypes() []string {
	return []string{
		string(PaymentTypeCash),
		string(PaymentTypePromptPay),
	}
}

// IsValid checks if the payment type is valid
func (p PaymentType) IsValid() bool {
	for _, valid := range AllPaymentTypes() {
		if strings.EqualFold(string(p), valid) {
			return true
		}
	}
	return false
}

// AllOrderStatusTypes returns all valid order status type values
func AllOrderStatusTypes() []string {
	return []string{
		string(OrderStatusTypePending),
		string(OrderStatusTypeFinding),
		string(OrderStatusTypePreparing),
		string(OrderStatusTypePickingUp),
		string(OrderStatusTypeDelivering),
		string(OrderStatusTypeArrived),
		string(OrderStatusTypeCompleted),
		string(OrderStatusTypeCanceled),
	}
}

// IsValid checks if the order status type is valid
func (o OrderStatusType) IsValid() bool {
	for _, valid := range AllOrderStatusTypes() {
		if strings.EqualFold(string(o), valid) {
			return true
		}
	}
	return false
}
