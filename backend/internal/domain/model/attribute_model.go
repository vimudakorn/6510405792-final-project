package model

type AttributeCreateRequest struct {
	Topic           string                        `json:"topic" validate:"required"`
	IsRequired      *bool                         `json:"is_required" validate:"required"`
	IsMultiple      bool                          `json:"is_multiple" validate:"required"`
	SelectedCount   int64                         `json:"selected_count"`
	AttributeValues []AttributeValueCreateRequest `json:"attribute_values"`
}

type AttributeUpdateRequest struct {
	AttributeID     *int64                        `json:"attribute_id,omitempty"`
	Topic           string                        `json:"topic" validate:"required"`
	IsRequired      bool                          `json:"is_required" validate:"required"`
	IsMultiple      bool                          `json:"is_multiple" validate:"required"`
	SelectedCount   int64                         `json:"selected_count"`
	AttributeValues []AttributeValueUpdateRequest `json:"attribute_values"`
}
