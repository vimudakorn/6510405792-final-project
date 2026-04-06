package types

import "strings"

type RiderDocumentType string

const (
	DocumentTypeStudentCardFront RiderDocumentType = "student_card_front"
	DocumentTypeStudentCardBack  RiderDocumentType = "student_card_back"
	DocumentTypeNationalIDFront  RiderDocumentType = "national_id_front"
	DocumentTypeNationalIDBack   RiderDocumentType = "national_id_back"
)

// AllDocumentTypes returns all valid document type values
func AllDocumentTypes() []string {
	return []string{
		string(DocumentTypeStudentCardFront),
		string(DocumentTypeStudentCardBack),
		string(DocumentTypeNationalIDFront),
		string(DocumentTypeNationalIDBack),
	}
}

// IsValid checks if the document type is valid
func (d RiderDocumentType) IsValid() bool {
	for _, valid := range AllDocumentTypes() {
		if strings.EqualFold(string(d), valid) {
			return true
		}
	}
	return false
}
