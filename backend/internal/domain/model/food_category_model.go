package model

type FoodCategoryCreateRequest struct {
	FoodCategoryName        string  `json:"food_category_name" validate:"required"`
	FoodCategoryDescription *string `json:"food_category_description"`
}

type FoodCategoryUpdateRequest struct {
	// get foodCategoryID from param
	FoodCategoryName        string  `json:"food_category_name" validate:"required"`
	FoodCategoryDescription *string `json:"food_category_description"`
}
