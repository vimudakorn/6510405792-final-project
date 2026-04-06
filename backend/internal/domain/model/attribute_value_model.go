package model

type AttributeValueCreateRequest struct {
	Topic string  `json:"topic" validate:"required"`
	Price float64 `json:"price" validate:"required"`
}

type AttributeValueUpdateRequest struct {
	AttributeValueID *int64  `json:"attribute_value_id,omitempty"`
	Topic            string  `json:"topic" validate:"required"`
	Price            float64 `json:"price" validate:"required"`
}
