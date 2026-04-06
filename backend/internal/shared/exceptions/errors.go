package exceptions

import (
	"fmt"
	"net/http"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

type ErrorCode string

type AppError struct {
	Code       ErrorCode `json:"code"`
	Message    string    `json:"message"`
	Details    *string   `json:"details,omitempty"`
	StatusCode int       `json:"status_code"`
	Cause      error     `json:"-"`
}

func (e *AppError) Error() string {
	if e.Details != nil && *e.Details != "" {
		return fmt.Sprintf("%s: %s (%s)", e.Code, e.Message, *e.Details)
	}
	return fmt.Sprintf("%s: %s", e.Code, e.Message)
}

func (e *AppError) Unwrap() error {
	return e.Cause
}

func NewAppError(code ErrorCode, message string, statusCode int) *AppError {
	return &AppError{
		Code:       code,
		Message:    message,
		StatusCode: statusCode,
	}
}

// Common HTTP Error Constructors
func NewBadRequestError(message string) *AppError {
	return NewAppError(constants.MsgBadRequest, message, http.StatusBadRequest)
}

func NewUnauthorizedError(message string) *AppError {
	return NewAppError(constants.MsgUnauthorized, message, http.StatusUnauthorized)
}

func NewForbiddenError(message string) *AppError {
	return NewAppError(constants.MsgForbidden, message, http.StatusForbidden)
}

func NewNotFoundError(message string) *AppError {
	return NewAppError(constants.MsgNotFound, message, http.StatusNotFound)
}

func NewConflictError(message string) *AppError {
	return NewAppError(constants.MsgConflict, message, http.StatusConflict)
}

func NewInternalServerError(message string) *AppError {
	return NewAppError(constants.MsgInternalError, message, http.StatusInternalServerError)
}

func NewServiceUnavailableError(message string) *AppError {
	return NewAppError(constants.MsgServiceUnavailable, message, http.StatusServiceUnavailable)
}
