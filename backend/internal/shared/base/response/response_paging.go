package base

import "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base"

// ResponsePaging represents a response with pagination (legacy - for backward compatibility)
type ResponsePaging[T any] struct {
	DataResponseBase[T] `json:"data"`
	Pagination          *base.PaginationBase `json:"pagination,omitempty"`
}

// NewResponsePaging creates a new ResponsePaging instance
func NewResponsePaging[T any](data interface{}, pagination *base.PaginationBase, statusCode int, message string) *ResponsePaging[T] {
	return &ResponsePaging[T]{
		DataResponseBase: *NewDataResponseBase[T](data, statusCode, message),
		Pagination:       pagination,
	}
}

// GetPagination returns pagination info
func (r *ResponsePaging[T]) GetPagination() *base.PaginationBase {
	return r.Pagination
}

// SetPagination sets pagination info
func (r *ResponsePaging[T]) SetPagination(pagination *base.PaginationBase) {
	r.Pagination = pagination
}

// UniversalResponsePaging represents a response with universal pagination that can handle both cursor and offset pagination
type UniversalResponsePaging[T any] struct {
	DataResponseBase[T] `json:"data"`
	Pagination          *base.UniversalPaginationBase `json:"pagination,omitempty"`
}

// NewUniversalResponsePaging creates a new UniversalResponsePaging instance
func NewUniversalResponsePaging[T any](data interface{}, pagination *base.UniversalPaginationBase, statusCode int, message string) *UniversalResponsePaging[T] {
	return &UniversalResponsePaging[T]{
		DataResponseBase: *NewDataResponseBase[T](data, statusCode, message),
		Pagination:       pagination,
	}
}

// NewUniversalResponsePagingWithOffset creates a new UniversalResponsePaging with offset pagination
func NewUniversalResponsePagingWithOffset[T any](
	data interface{},
	offsetPagination interface{},
	statusCode int,
	message string,
) *UniversalResponsePaging[T] {
	universalPagination := base.NewUniversalPaginationBaseWithOffset(offsetPagination)
	return &UniversalResponsePaging[T]{
		DataResponseBase: *NewDataResponseBase[T](data, statusCode, message),
		Pagination:       universalPagination,
	}
}

// NewUniversalResponsePagingWithCursor creates a new UniversalResponsePaging with cursor pagination
func NewUniversalResponsePagingWithCursor[T any](
	data interface{},
	cursorPagination interface{},
	statusCode int,
	message string,
) *UniversalResponsePaging[T] {
	universalPagination := base.NewUniversalPaginationBaseWithCursor(cursorPagination)
	return &UniversalResponsePaging[T]{
		DataResponseBase: *NewDataResponseBase[T](data, statusCode, message),
		Pagination:       universalPagination,
	}
}

// GetPagination returns pagination info
func (r *UniversalResponsePaging[T]) GetPagination() *base.UniversalPaginationBase {
	return r.Pagination
}

// SetPagination sets pagination info
func (r *UniversalResponsePaging[T]) SetPagination(pagination *base.UniversalPaginationBase) {
	r.Pagination = pagination
}

// GetOffsetPagination returns offset pagination if available
func (r *UniversalResponsePaging[T]) GetOffsetPagination() interface{} {
	if r.Pagination != nil {
		return r.Pagination.GetOffsetPagination()
	}
	return nil
}

// GetCursorPagination returns cursor pagination if available
func (r *UniversalResponsePaging[T]) GetCursorPagination() interface{} {
	if r.Pagination != nil {
		return r.Pagination.GetCursorPagination()
	}
	return nil
}

// IsOffsetPagination checks if this response uses offset pagination
func (r *UniversalResponsePaging[T]) IsOffsetPagination() bool {
	return r.Pagination != nil && r.Pagination.IsOffsetPagination()
}

// IsCursorPagination checks if this response uses cursor pagination
func (r *UniversalResponsePaging[T]) IsCursorPagination() bool {
	return r.Pagination != nil && r.Pagination.IsCursorPagination()
}
