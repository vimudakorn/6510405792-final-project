package types

import "strings"

type StoreType string
type StoreStatus string

const (
	StoreTypeDelivery StoreType = "delivery-only"
	StoreTypePickup   StoreType = "pick-up-only"
	StoreTypeBoth     StoreType = "both"
)

const (
	StoreStatusOpen  StoreStatus = "open"
	StoreStatusClose StoreStatus = "close"
	StoreStatusSoon  StoreStatus = "soon"
)

// AllStoreTypes returns all valid store type values
func AllStoreTypes() []string {
	return []string{
		string(StoreTypeDelivery),
		string(StoreTypePickup),
		string(StoreTypeBoth),
	}
}

// IsValid checks if the store type is valid
func (s StoreType) IsValid() bool {
	for _, valid := range AllStoreTypes() {
		if strings.EqualFold(string(s), valid) {
			return true
		}
	}
	return false
}

// AllStoreStatuses returns all valid store status values
func AllStoreStatuses() []string {
	return []string{
		string(StoreStatusOpen),
		string(StoreStatusClose),
		string(StoreStatusSoon),
	}
}

// IsValid checks if the store status is valid
func (s StoreStatus) IsValid() bool {
	for _, valid := range AllStoreStatuses() {
		if strings.EqualFold(string(s), valid) {
			return true
		}
	}
	return false
}
