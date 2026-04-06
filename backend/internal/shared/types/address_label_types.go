package types

import "strings"

type AddressLabelType string

const (
	AddressLabelTypeHome  AddressLabelType = "home"
	AddressLabelTypeWork  AddressLabelType = "work"
	AddressLabelTypeOther AddressLabelType = "other"
)

// AllAddressLabelTypes returns all valid address label type values
func AllAddressLabelTypes() []string {
	return []string{
		string(AddressLabelTypeHome),
		string(AddressLabelTypeWork),
		string(AddressLabelTypeOther),
	}
}

// IsValid checks if the address label type is valid
func (a AddressLabelType) IsValid() bool {
	for _, valid := range AllAddressLabelTypes() {
		if strings.EqualFold(string(a), valid) {
			return true
		}
	}
	return false
}
