package types

import "strings"

type GenderType string

const (
	GenderTypeFemale GenderType = "female"
	GenderTypeMale   GenderType = "male"
)

// AllGenderTypes returns all valid gender type values
func AllGenderTypes() []string {
	return []string{
		string(GenderTypeMale),
		string(GenderTypeFemale),
	}
}

// IsValid checks if the gender type is valid
func (g GenderType) IsValid() bool {
	for _, valid := range AllGenderTypes() {
		if strings.EqualFold(string(g), valid) {
			return true
		}
	}
	return false
}
