package model

import (
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type AddressCreateRequest struct {
	ContactName        string                  `json:"contact_name" validate:"required"`
	ContactPhoneNumber string                  `json:"contact_phone_number" validate:"required"`
	AddressName        string                  `json:"address_name" validate:"required"`
	AddressLine1       string                  `json:"address_line_1" validate:"required"`
	AddressLine2       *string                 `json:"address_line_2"`
	SubDistrict        string                  `json:"sub_district" validate:"required"`
	District           string                  `json:"district" validate:"required"`
	Province           string                  `json:"province" validate:"required"`
	ZipCode            string                  `json:"zip_code" validate:"required"`
	Latitude           float64                 `json:"latitude" validate:"required"`
	Longitude          float64                 `json:"longitude" validate:"required"`
	Label              *types.AddressLabelType `json:"label" validate:"omitempty,address_label"`
	Note               *string                 `json:"note"`
}

type AddressUpdateRequest struct {
	AddressID          int64                   `json:"address_id" validate:"required"`
	ContactName        string                  `json:"contact_name" validate:"required"`
	ContactPhoneNumber string                  `json:"contact_phone_number" validate:"required"`
	AddressName        string                  `json:"address_name" validate:"required"`
	AddressLine1       string                  `json:"address_line_1" validate:"required"`
	AddressLine2       *string                 `json:"address_line_2"`
	SubDistrict        string                  `json:"sub_district" validate:"required"`
	District           string                  `json:"district" validate:"required"`
	Province           string                  `json:"province" validate:"required"`
	ZipCode            string                  `json:"zip_code" validate:"required"`
	Latitude           float64                 `json:"latitude" validate:"required"`
	Longitude          float64                 `json:"longitude" validate:"required"`
	Label              *types.AddressLabelType `json:"label" validate:"omitempty,address_label"`
	Note               *string                 `json:"note"`
}

type FindAddressPaginationRequest struct {
	base.UniversalPaginationRequest
}

type FindAddressPaginationResponse struct {
	Addresses  []AddressResponse `json:"addresses"`
	Pagination interface{}       `json:"pagination"`
}

type AddressResponse struct {
	AddressID          int64                   `json:"address_id"`
	ContactName        string                  `json:"contact_name"`
	ContactPhoneNumber string                  `json:"contact_phone_number"`
	AddressName        string                  `json:"address_name"`
	AddressLine1       string                  `json:"address_line_1"`
	AddressLine2       *string                 `json:"address_line_2"`
	SubDistrict        string                  `json:"sub_district"`
	District           string                  `json:"district"`
	Province           string                  `json:"province"`
	ZipCode            string                  `json:"zip_code"`
	Latitude           float64                 `json:"latitude"`
	Longitude          float64                 `json:"longitude"`
	Label              *types.AddressLabelType `json:"label"`
	Note               *string                 `json:"note"`
}
