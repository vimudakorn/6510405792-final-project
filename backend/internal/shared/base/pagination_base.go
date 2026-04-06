package base

import (
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/cursor_pagination"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
)

// PaginationType represents the type of pagination
type PaginationType string

const (
	PaginationTypeCursor PaginationType = "cursor"
	PaginationTypeOffset PaginationType = "offset"
)

// PaginationBase represents pagination information (legacy - for backward compatibility)
type PaginationBase struct {
	Page      int    `json:"page" example:"1"`
	PageSize  int    `json:"pageSize" example:"10"`
	TotalRow  int    `json:"totalRow"`
	TotalAll  int    `json:"totalAll"`
	TotalPage int    `json:"totalPage"`
	SortField string `json:"sortField,omitempty"`
	SortType  string `json:"sortType,omitempty"`
}

// UniversalPaginationBase represents a universal pagination structure that can handle both cursor and offset pagination
type UniversalPaginationBase struct {
	Type             PaginationType `json:"type" example:"offset"`
	OffsetPagination interface{}    `json:"offset_pagination,omitempty"`
	CursorPagination interface{}    `json:"cursor_pagination,omitempty"`
}

// NewPaginationBase creates a new PaginationBase instance
func NewPaginationBase(data ...map[string]interface{}) *PaginationBase {
	p := &PaginationBase{}
	if len(data) > 0 {
		if page, ok := data[0]["page"].(int); ok {
			p.Page = page
		}
		if pageSize, ok := data[0]["pageSize"].(int); ok {
			p.PageSize = pageSize
		}
		if totalRow, ok := data[0]["totalRow"].(int); ok {
			p.TotalRow = totalRow
		}
		if totalAll, ok := data[0]["totalAll"].(int); ok {
			p.TotalAll = totalAll
		}
		if totalPage, ok := data[0]["totalPage"].(int); ok {
			p.TotalPage = totalPage
		}
		if sortField, ok := data[0]["sortField"].(string); ok {
			p.SortField = sortField
		}
		if sortType, ok := data[0]["sortType"].(string); ok {
			p.SortType = sortType
		}
	}
	return p
}

// SetTotalRow sets total row and calculates total pages
func (p *PaginationBase) SetTotalRow(total int) {
	p.TotalRow = total
	if total <= p.PageSize {
		p.TotalPage = 1
	} else {
		pages := total / p.PageSize
		if total%p.PageSize > 0 {
			pages++
		}
		p.TotalPage = pages
	}
}

// SetPage sets the page number
func (p *PaginationBase) SetPage(page int) {
	p.Page = page
}

// SetPageSize sets the page size
func (p *PaginationBase) SetPageSize(pageSize int) {
	p.PageSize = pageSize
}

// SetTotalAll sets the total all count
func (p *PaginationBase) SetTotalAll(totalAll int) {
	p.TotalAll = totalAll
}

// SetTotalPage sets the total page count
func (p *PaginationBase) SetTotalPage(totalPage int) {
	p.TotalPage = totalPage
}

// SetSortField sets the sort field
func (p *PaginationBase) SetSortField(sortField string) {
	p.SortField = sortField
}

// SetSortType sets the sort type
func (p *PaginationBase) SetSortType(sortType string) {
	p.SortType = sortType
}

// GetStartRow calculates the starting row for current page
func (p *PaginationBase) GetStartRow() int {
	return (p.Page-1)*p.PageSize + 1
}

// NewUniversalPaginationBase creates a new UniversalPaginationBase instance
func NewUniversalPaginationBase(paginationType PaginationType) *UniversalPaginationBase {
	return &UniversalPaginationBase{
		Type: paginationType,
	}
}

// NewUniversalPaginationBaseWithOffset creates a new UniversalPaginationBase with offset pagination
func NewUniversalPaginationBaseWithOffset(offsetPagination interface{}) *UniversalPaginationBase {
	return &UniversalPaginationBase{
		Type:             PaginationTypeOffset,
		OffsetPagination: offsetPagination,
	}
}

// NewUniversalPaginationBaseWithCursor creates a new UniversalPaginationBase with cursor pagination
func NewUniversalPaginationBaseWithCursor(cursorPagination interface{}) *UniversalPaginationBase {
	return &UniversalPaginationBase{
		Type:             PaginationTypeCursor,
		CursorPagination: cursorPagination,
	}
}

// GetType returns the pagination type
func (u *UniversalPaginationBase) GetType() PaginationType {
	return u.Type
}

// SetType sets the pagination type
func (u *UniversalPaginationBase) SetType(paginationType PaginationType) {
	u.Type = paginationType
}

// GetOffsetPagination returns the offset pagination
func (u *UniversalPaginationBase) GetOffsetPagination() interface{} {
	return u.OffsetPagination
}

// SetOffsetPagination sets the offset pagination
func (u *UniversalPaginationBase) SetOffsetPagination(offsetPagination interface{}) {
	u.OffsetPagination = offsetPagination
	u.Type = PaginationTypeOffset
}

// GetCursorPagination returns the cursor pagination
func (u *UniversalPaginationBase) GetCursorPagination() interface{} {
	return u.CursorPagination
}

// SetCursorPagination sets the cursor pagination
func (u *UniversalPaginationBase) SetCursorPagination(cursorPagination interface{}) {
	u.CursorPagination = cursorPagination
	u.Type = PaginationTypeCursor
}

// IsOffsetPagination checks if this is offset pagination
func (u *UniversalPaginationBase) IsOffsetPagination() bool {
	return u.Type == PaginationTypeOffset
}

// IsCursorPagination checks if this is cursor pagination
func (u *UniversalPaginationBase) IsCursorPagination() bool {
	return u.Type == PaginationTypeCursor
}

// UniversalPaginationRequest represents a universal pagination request that can be used by any model
type UniversalPaginationRequest struct {
	// Cursor pagination options
	CursorOptions *cursor_pagination.CursorPageOptionsDto `json:"cursor_options,omitempty"`

	// Offset pagination options
	OffsetOptions *offset_pagination.PageOptionsDto `json:"offset_options,omitempty"`

	// Pagination type: "cursor" or "offset"
	PaginationType PaginationType `json:"pagination_type" validate:"required,oneof=cursor offset"`
}

// NewUniversalPaginationRequest creates a new UniversalPaginationRequest
func NewUniversalPaginationRequest(paginationType PaginationType) *UniversalPaginationRequest {
	req := &UniversalPaginationRequest{
		PaginationType: paginationType,
	}

	switch paginationType {
	case PaginationTypeCursor:
		req.CursorOptions = cursor_pagination.NewCursorPageOptionsDto()
	case PaginationTypeOffset:
		req.OffsetOptions = offset_pagination.NewPageOptionsDto()
	}

	return req
}

// IsCursorPagination checks if using cursor pagination
func (u *UniversalPaginationRequest) IsCursorPagination() bool {
	return u.PaginationType == PaginationTypeCursor
}

// IsOffsetPagination checks if using offset pagination
func (u *UniversalPaginationRequest) IsOffsetPagination() bool {
	return u.PaginationType == PaginationTypeOffset
}

// GetCursorOptions returns cursor options if available
func (u *UniversalPaginationRequest) GetCursorOptions() *cursor_pagination.CursorPageOptionsDto {
	return u.CursorOptions
}

// GetOffsetOptions returns offset options if available
func (u *UniversalPaginationRequest) GetOffsetOptions() *offset_pagination.PageOptionsDto {
	return u.OffsetOptions
}

// SetCursorOptions sets cursor options and updates pagination type
func (u *UniversalPaginationRequest) SetCursorOptions(options *cursor_pagination.CursorPageOptionsDto) {
	u.CursorOptions = options
	u.PaginationType = PaginationTypeCursor
	u.OffsetOptions = nil // Clear offset options when using cursor
}

// SetOffsetOptions sets offset options and updates pagination type
func (u *UniversalPaginationRequest) SetOffsetOptions(options *offset_pagination.PageOptionsDto) {
	u.OffsetOptions = options
	u.PaginationType = PaginationTypeOffset
	u.CursorOptions = nil // Clear cursor options when using offset
}

// NewPaginationRequest creates a new UniversalPaginationRequest (generic constructor for any model)
func NewPaginationRequest(paginationType PaginationType) *UniversalPaginationRequest {
	return NewUniversalPaginationRequest(paginationType)
}
