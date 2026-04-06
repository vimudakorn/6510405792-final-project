package offset_pagination

import (
	"strconv"
	"strings"

	"github.com/go-playground/validator/v10"
)

const (
	DefaultPageLimit = 10
	DefaultOffset    = 0
	MaxPageLimit     = 100
)

// Order represents sort order
type Order string

const (
	OrderASC  Order = "ASC"
	OrderDESC Order = "DESC"
)

// PageOptionsDto represents offset pagination options
type PageOptionsDto struct {
	Size     *int    `json:"size,omitempty" query:"size" validate:"omitempty,min=1,max=100"`
	Offset   *int    `json:"offset,omitempty" query:"offset" validate:"omitempty,min=0"`
	SortBy   *string `json:"sort_by,omitempty" query:"sort_by" validate:"omitempty"`
	SortType *Order  `json:"sort_type,omitempty" query:"sort_type" validate:"omitempty,oneof=ASC DESC"`
	Query    *string `json:"q,omitempty" query:"q" validate:"omitempty"`
}

// NewPageOptionsDto creates a new PageOptionsDto with default values
func NewPageOptionsDto() *PageOptionsDto {
	defaultSize := DefaultPageLimit
	defaultOffset := DefaultOffset
	return &PageOptionsDto{
		Size:   &defaultSize,
		Offset: &defaultOffset,
	}
}

// GetSize returns the size with default value if not set
func (p *PageOptionsDto) GetSize() int {
	if p.Size == nil {
		return DefaultPageLimit
	}
	if *p.Size > MaxPageLimit {
		return MaxPageLimit
	}
	if *p.Size < 1 {
		return DefaultPageLimit
	}
	return *p.Size
}

// getOffsetFromQuery returns page index (0-based) from query "offset". offset=0 → page 1, offset=1 → page 2. Default 0 when not set or invalid.
func (p *PageOptionsDto) getOffsetFromQuery() int {
	if p.Offset == nil || *p.Offset < 0 {
		return DefaultOffset
	}
	return *p.Offset
}

// GetOffset returns the DB offset: offset * size. offset=0 → 0, offset=1 → size, etc.
func (p *PageOptionsDto) GetOffset() int {
	return p.getOffsetFromQuery() * p.GetSize()
}

// GetSortBy returns the sort field
func (p *PageOptionsDto) GetSortBy() *string {
	return p.SortBy
}

// GetSortType returns the sort type
func (p *PageOptionsDto) GetSortType() *Order {
	return p.SortType
}

// GetQuery returns the search query
func (p *PageOptionsDto) GetQuery() *string {
	return p.Query
}

// Validate validates the page options
func (p *PageOptionsDto) Validate() error {
	validate := validator.New()
	return validate.Struct(p)
}

// IsSort checks if sorting is enabled
func (p *PageOptionsDto) IsSort() bool {
	return p.SortBy != nil && p.SortType != nil && *p.SortBy != "" && *p.SortType != ""
}

// IsPagination checks if pagination is enabled
func (p *PageOptionsDto) IsPagination() bool {
	return p.Size != nil && p.Offset != nil
}

// GetPage returns current page (1-based). offset in query = page index (0-based): offset=0 → page 1, offset=1 → page 2.
func (p *PageOptionsDto) GetPage() int {
	return p.getOffsetFromQuery() + 1
}

// GetNextPage calculates next page number
func (p *PageOptionsDto) GetNextPage(totalPages int) *int {
	currentPage := p.GetPage()
	if currentPage < totalPages {
		nextPage := currentPage + 1
		return &nextPage
	}
	return nil
}

// GetPreviousPage calculates previous page number
func (p *PageOptionsDto) GetPreviousPage() *int {
	currentPage := p.GetPage()
	if currentPage > 1 {
		prevPage := currentPage - 1
		return &prevPage
	}
	return nil
}

// HasQuery checks if search query is provided
func (p *PageOptionsDto) HasQuery() bool {
	return p.Query != nil && *p.Query != ""
}

// ParseSortType parses string to Order type
// Supports both uppercase and lowercase (e.g., "ASC", "asc", "DESC", "desc")
func ParseSortType(sortType string) Order {
	upperSortType := strings.ToUpper(strings.TrimSpace(sortType))
	switch upperSortType {
	case "ASC":
		return OrderASC
	case "DESC":
		return OrderDESC
	default:
		return OrderASC
	}
}

// String returns string representation of Order
func (o Order) String() string {
	return string(o)
}

// ParsePageOptionsFromQuery parses page options from query parameters
func ParsePageOptionsFromQuery(queryParams map[string]string) *PageOptionsDto {
	options := NewPageOptionsDto()

	if sizeStr, exists := queryParams["size"]; exists {
		if size, err := strconv.Atoi(sizeStr); err == nil {
			options.Size = &size
		}
	}

	if offsetStr, exists := queryParams["offset"]; exists && offsetStr != "" {
		if offset, err := strconv.Atoi(offsetStr); err == nil && offset >= 0 {
			options.Offset = &offset
		}
	}

	if sortBy, exists := queryParams["sort_by"]; exists && sortBy != "" {
		options.SortBy = &sortBy
	}

	if sortType, exists := queryParams["sort_type"]; exists && sortType != "" {
		order := ParseSortType(sortType)
		options.SortType = &order
	}

	if query, exists := queryParams["q"]; exists && query != "" {
		options.Query = &query
	}

	return options
}
