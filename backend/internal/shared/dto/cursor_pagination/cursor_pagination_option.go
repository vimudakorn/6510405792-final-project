package cursor_pagination

import "github.com/go-playground/validator/v10"

const (
	DefaultPageLimit = 10
	MaxPageLimit     = 100
)

// CursorPageOptionsDto represents cursor pagination options
type CursorPageOptionsDto struct {
	AfterCursor  *string `json:"after_cursor,omitempty" query:"after_cursor" validate:"omitempty"`
	BeforeCursor *string `json:"before_cursor,omitempty" query:"before_cursor" validate:"omitempty"`
	Limit        *int    `json:"limit,omitempty" query:"limit" validate:"omitempty,min=1,max=100"`
	Query        *string `json:"q,omitempty" query:"q" validate:"omitempty"`
}

// NewCursorPageOptionsDto creates a new CursorPageOptionsDto with default values
func NewCursorPageOptionsDto() *CursorPageOptionsDto {
	defaultLimit := DefaultPageLimit
	return &CursorPageOptionsDto{
		Limit: &defaultLimit,
	}
}

// GetLimit returns the limit with default value if not set
func (c *CursorPageOptionsDto) GetLimit() int {
	if c.Limit == nil {
		return DefaultPageLimit
	}
	if *c.Limit > MaxPageLimit {
		return MaxPageLimit
	}
	if *c.Limit < 1 {
		return DefaultPageLimit
	}
	return *c.Limit
}

// GetAfterCursor returns the after cursor
func (c *CursorPageOptionsDto) GetAfterCursor() *string {
	return c.AfterCursor
}

// GetBeforeCursor returns the before cursor
func (c *CursorPageOptionsDto) GetBeforeCursor() *string {
	return c.BeforeCursor
}

// GetQuery returns the search query
func (c *CursorPageOptionsDto) GetQuery() *string {
	return c.Query
}

// Validate validates the cursor page options
func (c *CursorPageOptionsDto) Validate() error {
	validate := validator.New()
	return validate.Struct(c)
}

// HasAfterCursor checks if after cursor is provided
func (c *CursorPageOptionsDto) HasAfterCursor() bool {
	return c.AfterCursor != nil && *c.AfterCursor != ""
}

// HasBeforeCursor checks if before cursor is provided
func (c *CursorPageOptionsDto) HasBeforeCursor() bool {
	return c.BeforeCursor != nil && *c.BeforeCursor != ""
}

// HasQuery checks if search query is provided
func (c *CursorPageOptionsDto) HasQuery() bool {
	return c.Query != nil && *c.Query != ""
}
