package handler

import (
	"encoding/json"
	"log/slog"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/validator"
)

type AuthHandler struct {
	authUsecase usecase.AuthUsecase
}

func NewAuthHandler(authHandler usecase.AuthUsecase) *AuthHandler {
	return &AuthHandler{authUsecase: authHandler}
}

// Login handler
func (h *AuthHandler) Login(c *fiber.Ctx) error {
	req := &model.LoginRequest{}

	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	resp, err := h.authUsecase.Login(c.Context(), req)
	if err != nil {
		slog.Error("Failed to login", "error", err)
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusOK, constants.MsgLoginSuccess, resp)
}

// GoogleLogin handler
func (h *AuthHandler) GoogleLogin(c *fiber.Ctx) error {
	req := &model.GoogleLoginRequest{}

	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	resp, err := h.authUsecase.GoogleLogin(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusOK, constants.MsgLoginSuccess, resp)
}

// RefreshToken handler
func (h *AuthHandler) RefreshToken(c *fiber.Ctx) error {
	resp, err := h.authUsecase.RefreshToken(c.Context())
	if err != nil {
		slog.Error("Failed to refresh token", "error", err)
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, resp)
}

// Register handler
func (h *AuthHandler) Register(c *fiber.Ctx) error {
	email := c.FormValue("email")
	password := c.FormValue("password")
	firstname := c.FormValue("firstname")
	lastname := c.FormValue("lastname")
	dobStr := c.FormValue("dob") // e.g. "1994-05-12"
	dob, err := time.Parse("2006-01-02", dobStr)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, "invalid dob format, expected YYYY-MM-DD")
	}
	phone_number := c.FormValue("phone_number")
	genderStr := c.FormValue("gender")
	gender := types.GenderType(genderStr)

	// Use ParseFormFileOptional instead of ParseFormFile
	formFileData, err := utils.ParseFormFileOptional(c, "file")
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, err.Error())
	}

	req := &model.RegisterRequest{
		Email:        email,
		Password:     password,
		FirstName:    firstname,
		LastName:     lastname,
		DOB:          dob,
		Gender:       gender,
		PhoneNumber:  phone_number,
		ProfileImage: formFileData, // Can be nil now
	}

	// Validate the struct directly
	if err := validator.ValidateStruct(req); err != nil {
		key, tmpl := validator.GetFirstValidationKeyAndTemplate(err)
		appErr := exceptions.NewBadRequestError(key)
		if tmpl != nil {
			if b, e := json.Marshal(tmpl); e == nil {
				s := string(b)
				appErr.Details = &s
			}
		}
		return response.HandleError(c, appErr)
	}

	if err := h.authUsecase.Register(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusCreated, "create user success", nil)
}
