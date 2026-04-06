package offset_pagination

// OffsetPaginationDto represents offset pagination metadata
type OffsetPaginationDto struct {
	Type         string `json:"type" example:"offset"`
	Limit        int    `json:"limit" example:"10"`
	CurrentPage  int    `json:"current_page" example:"1"`
	NextPage     *int   `json:"next_page,omitempty" example:"2"`
	PreviousPage *int   `json:"previous_page,omitempty" example:"null"`
	TotalRecords int    `json:"total_records" example:"100"`
	TotalPages   int    `json:"total_pages" example:"10"`
}

// NewOffsetPaginationDto creates a new OffsetPaginationDto instance
func NewOffsetPaginationDto(
	totalRecords int,
	pageOptions *PageOptionsDto,
) *OffsetPaginationDto {
	limit := pageOptions.GetSize()
	totalPages := 0
	if limit > 0 {
		totalPages = (totalRecords + limit - 1) / limit // Ceiling division
	}
	currentPage := pageOptions.GetPage()

	return &OffsetPaginationDto{
		Type:         "offset",
		Limit:        limit,
		TotalRecords: totalRecords,
		TotalPages:   totalPages,
		CurrentPage:  currentPage,
		NextPage:     pageOptions.GetNextPage(totalPages),
		PreviousPage: pageOptions.GetPreviousPage(),
	}
}

// GetLimit returns the limit
func (o *OffsetPaginationDto) GetLimit() int {
	return o.Limit
}

// GetCurrentPage returns the current page
func (o *OffsetPaginationDto) GetCurrentPage() int {
	return o.CurrentPage
}

// GetNextPage returns the next page
func (o *OffsetPaginationDto) GetNextPage() *int {
	return o.NextPage
}

// GetPreviousPage returns the previous page
func (o *OffsetPaginationDto) GetPreviousPage() *int {
	return o.PreviousPage
}

// GetTotalRecords returns the total records
func (o *OffsetPaginationDto) GetTotalRecords() int {
	return o.TotalRecords
}

// GetTotalPages returns the total pages
func (o *OffsetPaginationDto) GetTotalPages() int {
	return o.TotalPages
}

// SetLimit sets the limit
func (o *OffsetPaginationDto) SetLimit(limit int) {
	o.Limit = limit
}

// SetCurrentPage sets the current page
func (o *OffsetPaginationDto) SetCurrentPage(currentPage int) {
	o.CurrentPage = currentPage
}

// SetNextPage sets the next page
func (o *OffsetPaginationDto) SetNextPage(nextPage *int) {
	o.NextPage = nextPage
}

// SetPreviousPage sets the previous page
func (o *OffsetPaginationDto) SetPreviousPage(previousPage *int) {
	o.PreviousPage = previousPage
}

// SetTotalRecords sets the total records
func (o *OffsetPaginationDto) SetTotalRecords(totalRecords int) {
	o.TotalRecords = totalRecords
}

// SetTotalPages sets the total pages
func (o *OffsetPaginationDto) SetTotalPages(totalPages int) {
	o.TotalPages = totalPages
}

// HasNextPage checks if there is a next page
func (o *OffsetPaginationDto) HasNextPage() bool {
	return o.NextPage != nil
}

// HasPreviousPage checks if there is a previous page
func (o *OffsetPaginationDto) HasPreviousPage() bool {
	return o.PreviousPage != nil
}
