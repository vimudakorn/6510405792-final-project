package base

// DataResponseBase represents a response for list data
type DataResponseBase[T any] struct {
	ResponseBase
	Data interface{} `json:"data,omitempty"` // Can be T or []T
}

// NewDataResponseBase creates a new DataResponseBase instance
func NewDataResponseBase[T any](data interface{}, statusCode int, message string) *DataResponseBase[T] {
	return &DataResponseBase[T]{
		ResponseBase: *NewResponseBase(statusCode, message),
		Data:         data,
	}
}

// SetData sets the data
func (r *DataResponseBase[T]) SetData(data interface{}) {
	r.Data = data
}

// GetData returns the data
func (r *DataResponseBase[T]) GetData() interface{} {
	return r.Data
}
