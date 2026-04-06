package offset_pagination

import (
	"time"
)

// OffsetPaginatedDto represents a paginated response with offset pagination
type OffsetPaginatedDto[T any] struct {
	StatusCode int                  `json:"statusCode"`
	Message    string               `json:"message,omitempty"`
	Timestamp  time.Time            `json:"timestamp"`
	Data       []T                  `json:"data"`
	Pagination *OffsetPaginationDto `json:"pagination"`
}

// NewOffsetPaginatedDto creates a new OffsetPaginatedDto instance
func NewOffsetPaginatedDto[T any](
	data []T,
	pagination *OffsetPaginationDto,
	statusCode int,
	message string,
) *OffsetPaginatedDto[T] {
	return &OffsetPaginatedDto[T]{
		StatusCode: statusCode,
		Message:    message,
		Timestamp:  time.Now().UTC(),
		Data:       data,
		Pagination: pagination,
	}
}

// GetData returns the data
func (o *OffsetPaginatedDto[T]) GetData() []T {
	return o.Data
}

// SetData sets the data
func (o *OffsetPaginatedDto[T]) SetData(data []T) {
	o.Data = data
}

// GetPagination returns the pagination info
func (o *OffsetPaginatedDto[T]) GetPagination() *OffsetPaginationDto {
	return o.Pagination
}

// SetPagination sets the pagination info
func (o *OffsetPaginatedDto[T]) SetPagination(pagination *OffsetPaginationDto) {
	o.Pagination = pagination
}
