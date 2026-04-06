package model

type StoreCategoryCreateRequest struct {
	CategoryName string  `json:"category_name" validate:"required"`
	CategoryDesc *string `json:"category_desc"`
}

type StoreCategoryUpdateRequest struct {
	// get storecCategoryID from params ?
	// StoreCategoryID int64   `json:"-"`
	CategoryName string  `json:"category_name" validate:"required"`
	CategoryDesc *string `json:"category_desc"`
}

type StoreCategoryResponse struct {
	StoreCategoryID int64   `json:"store_category_id"`
	CategoryName    string  `json:"category_name"`
	CategoryDesc    *string `json:"category_desc,omitempty"`
}
