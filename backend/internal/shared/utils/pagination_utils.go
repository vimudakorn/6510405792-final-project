package utils

import (
	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/dto/offset_pagination"
)

// ParsePaginationFromQuery parses pagination query parameters from Fiber context
// and sets them to the UniversalPaginationRequest
//
// Common query parameters:
//   - size: page size (default handled by PageOptionsDto)
//   - offset: offset for pagination (default handled by PageOptionsDto)
//   - sort_by: field to sort by
//   - sort_type: sort direction (asc/desc)
//   - q: optional search query
//
// Additional query parameters can be passed via additionalParams map
func ParsePaginationFromQuery(c *fiber.Ctx, req *base.UniversalPaginationRequest, additionalParams ...map[string]string) {
	// Build query parameters map
	qp := map[string]string{
		"size":      c.Query("size"),
		"offset":    c.Query("offset"),
		"sort_by":   c.Query("sort_by"),
		"sort_type": c.Query("sort_type"),
	}

	// Add optional "q" parameter (commonly used for search)
	if q := c.Query("q"); q != "" {
		qp["q"] = q
	}

	// Merge additional parameters if provided
	for _, params := range additionalParams {
		for k, v := range params {
			if v != "" {
				qp[k] = v
			}
		}
	}

	// Parse and set offset options
	req.SetOffsetOptions(offset_pagination.ParsePageOptionsFromQuery(qp))
}

// InitUniversalOffsetPaginationFromQuery sets dest to offset pagination and fills it from query
// (size, offset, sort_by, sort_type, q). Use this as the single standard for list endpoints that use offset pagination.
func InitUniversalOffsetPaginationFromQuery(c *fiber.Ctx, dest *base.UniversalPaginationRequest, additionalParams ...map[string]string) {
	*dest = *base.NewPaginationRequest(base.PaginationTypeOffset)
	ParsePaginationFromQuery(c, dest, additionalParams...)
}

// ParsePaginationOptionsFromQuery returns PageOptionsDto directly
// Useful when you need the options object without setting it to a request
func ParsePaginationOptionsFromQuery(c *fiber.Ctx, additionalParams ...map[string]string) *offset_pagination.PageOptionsDto {
	// Build query parameters map
	qp := map[string]string{
		"size":      c.Query("size"),
		"offset":    c.Query("offset"),
		"sort_by":   c.Query("sort_by"),
		"sort_type": c.Query("sort_type"),
	}

	// Add optional "q" parameter (commonly used for search)
	if q := c.Query("q"); q != "" {
		qp["q"] = q
	}

	// Merge additional parameters if provided
	for _, params := range additionalParams {
		for k, v := range params {
			if v != "" {
				qp[k] = v
			}
		}
	}

	return offset_pagination.ParsePageOptionsFromQuery(qp)
}
