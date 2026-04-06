package cursor_pagination

// CursorPaginationDto represents cursor pagination metadata
type CursorPaginationDto struct {
	Type         string  `json:"type" example:"cursor"`
	Limit        int     `json:"limit" example:"10"`
	AfterCursor  *string `json:"after_cursor,omitempty" example:"eyJpZCI6MTIzfQ=="`
	BeforeCursor *string `json:"before_cursor,omitempty" example:"eyJpZCI6MTIzfQ=="`
	TotalRecords int     `json:"total_records" example:"100"`
}

// NewCursorPaginationDto creates a new CursorPaginationDto instance
func NewCursorPaginationDto(
	totalRecords int,
	afterCursor *string,
	beforeCursor *string,
	pageOptions *CursorPageOptionsDto,
) *CursorPaginationDto {
	return &CursorPaginationDto{
		Type:         "cursor",
		Limit:        pageOptions.GetLimit(),
		AfterCursor:  afterCursor,
		BeforeCursor: beforeCursor,
		TotalRecords: totalRecords,
	}
}

// GetLimit returns the limit
func (c *CursorPaginationDto) GetLimit() int {
	return c.Limit
}

// GetAfterCursor returns the after cursor
func (c *CursorPaginationDto) GetAfterCursor() *string {
	return c.AfterCursor
}

// GetBeforeCursor returns the before cursor
func (c *CursorPaginationDto) GetBeforeCursor() *string {
	return c.BeforeCursor
}

// GetTotalRecords returns the total records
func (c *CursorPaginationDto) GetTotalRecords() int {
	return c.TotalRecords
}

// SetLimit sets the limit
func (c *CursorPaginationDto) SetLimit(limit int) {
	c.Limit = limit
}

// SetAfterCursor sets the after cursor
func (c *CursorPaginationDto) SetAfterCursor(afterCursor *string) {
	c.AfterCursor = afterCursor
}

// SetBeforeCursor sets the before cursor
func (c *CursorPaginationDto) SetBeforeCursor(beforeCursor *string) {
	c.BeforeCursor = beforeCursor
}

// SetTotalRecords sets the total records
func (c *CursorPaginationDto) SetTotalRecords(totalRecords int) {
	c.TotalRecords = totalRecords
}
