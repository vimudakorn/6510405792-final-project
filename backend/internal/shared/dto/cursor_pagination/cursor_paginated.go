package cursor_pagination

import (
	"time"
)

// CursorPaginatedDto represents a paginated response with cursor pagination
type CursorPaginatedDto[T any] struct {
	StatusCode int                  `json:"statusCode"`
	Message    string               `json:"message,omitempty"`
	Timestamp  time.Time            `json:"timestamp"`
	Data       []T                  `json:"data"`
	Pagination *CursorPaginationDto `json:"pagination"`
}

// NewCursorPaginatedDto creates a new CursorPaginatedDto instance
func NewCursorPaginatedDto[T any](
	data []T,
	pagination *CursorPaginationDto,
	statusCode int,
	message string,
) *CursorPaginatedDto[T] {
	return &CursorPaginatedDto[T]{
		StatusCode: statusCode,
		Message:    message,
		Timestamp:  time.Now().UTC(),
		Data:       data,
		Pagination: pagination,
	}
}

// GetData returns the data
func (c *CursorPaginatedDto[T]) GetData() []T {
	return c.Data
}

// SetData sets the data
func (c *CursorPaginatedDto[T]) SetData(data []T) {
	c.Data = data
}

// GetPagination returns the pagination info
func (c *CursorPaginatedDto[T]) GetPagination() *CursorPaginationDto {
	return c.Pagination
}

// SetPagination sets the pagination info
func (c *CursorPaginatedDto[T]) SetPagination(pagination *CursorPaginationDto) {
	c.Pagination = pagination
}
