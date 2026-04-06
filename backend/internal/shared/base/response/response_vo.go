package base

// ResponseVo represents a response with single data object
type ResponseVo[T any] struct {
	ResponseBase
	Data T `json:"data,omitempty"`
}

// NewResponseVo creates a new ResponseVo instance
func NewResponseVo[T any](data T, statusCode int, message string) *ResponseVo[T] {
	return &ResponseVo[T]{
		ResponseBase: *NewResponseBase(statusCode, message),
		Data:         data,
	}
}

// GetData returns the data
func (r *ResponseVo[T]) GetData() T {
	return r.Data
}

// SetData sets the data
func (r *ResponseVo[T]) SetData(data T) {
	r.Data = data
}
