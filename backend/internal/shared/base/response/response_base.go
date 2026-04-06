package base

import (
	"encoding/json"
	"log/slog"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
)

// ResponseBase represents the base response structure
type ResponseBase struct {
	StatusCode int       `json:"statusCode"`
	Message    string    `json:"message,omitempty"`
	Timestamp  time.Time `json:"timestamp"`
}

// NewResponseBase creates a new ResponseBase instance
func NewResponseBase(statusCode int, message string) *ResponseBase {
	return &ResponseBase{
		StatusCode: statusCode,
		Message:    message,
		Timestamp:  time.Now().UTC(),
	}
}

// SetStatusCode sets the status code
func (r *ResponseBase) SetStatusCode(statusCode int) {
	r.StatusCode = statusCode
}

// SetMessage sets the message
func (r *ResponseBase) SetMessage(message string) {
	r.Message = message
}

// Legacy response structure for backward compatibility
type BaseResponse struct {
	Header HeaderResponse `json:"header"`
	Data   interface{}    `json:"data,omitempty"`
}

// PaginationResponse represents response structure with header, data, and pagination
type PaginationResponse struct {
	Header     HeaderResponse `json:"header"`
	Data       interface{}    `json:"data,omitempty"`
	Pagination interface{}    `json:"pagination,omitempty"`
}

// Header response struct
type HeaderResponse struct {
	StatusCode int       `json:"statusCode"`
	Message    string    `json:"message,omitempty"`
	Timestamp  time.Time `json:"timestamp"`
}

// Utility functions for Fiber responses

// Success creates a success response with message and data
func Success(c *fiber.Ctx, statusCode int, messageKey string, data interface{}) error {
	response := BaseResponse{
		Header: HeaderResponse{
			StatusCode: statusCode,
			Message:    messageKey,
			Timestamp:  time.Now().UTC(),
		},
		Data: data,
	}
	return c.Status(statusCode).JSON(response)
}

// SuccessWithoutMessage creates a success response with only data
func SuccessWithoutMessage(c *fiber.Ctx, statusCode int, data interface{}) error {
	response := BaseResponse{
		Header: HeaderResponse{
			StatusCode: statusCode,
			Timestamp:  time.Now().UTC(),
		},
		Data: data,
	}
	return c.Status(statusCode).JSON(response)
}

// Error creates an error response with message
func Error(c *fiber.Ctx, statusCode int, messageKey string) error {
	response := BaseResponse{
		Header: HeaderResponse{
			StatusCode: statusCode,
			Message:    messageKey,
			Timestamp:  time.Now().UTC(),
		},
	}
	return c.Status(statusCode).JSON(response)
}

// ErrorWithData creates an error response with message and additional data
func ErrorWithData(c *fiber.Ctx, statusCode int, messageKey string, data interface{}) error {
	response := BaseResponse{
		Header: HeaderResponse{
			StatusCode: statusCode,
			Message:    messageKey,
			Timestamp:  time.Now().UTC(),
		},
		Data: data,
	}
	return c.Status(statusCode).JSON(response)
}

// SuccessWithPagination creates a success response with data and pagination
func SuccessWithPagination(c *fiber.Ctx, statusCode int, messageKey string, data interface{}, pagination interface{}) error {
	response := PaginationResponse{
		Header: HeaderResponse{
			StatusCode: statusCode,
			Message:    messageKey,
			Timestamp:  time.Now().UTC(),
		},
		Data:       data,
		Pagination: pagination,
	}
	return c.Status(statusCode).JSON(response)
}

// ErrorWithTemplate creates an error response with template parameters
func ErrorWithTemplate(c *fiber.Ctx, statusCode int, messageKey string, templateData map[string]string) error {
	msg := messageKey
	response := BaseResponse{
		Header: HeaderResponse{
			StatusCode: statusCode,
			Message:    msg,
			Timestamp:  time.Now().UTC(),
		},
	}
	return c.Status(statusCode).JSON(response)
}

// SuccessWithTemplate creates a success response with template parameters
func SuccessWithTemplate(c *fiber.Ctx, statusCode int, messageKey string, data interface{}, templateData map[string]interface{}) error {
	msg := messageKey
	response := BaseResponse{
		Header: HeaderResponse{
			StatusCode: statusCode,
			Message:    msg,
			Timestamp:  time.Now().UTC(),
		},
		Data: data,
	}
	return c.Status(statusCode).JSON(response)
}

// HandleError handles application errors by checking the error type and returning appropriate response
func HandleError(c *fiber.Ctx, err error) error {
	// Check if it's our custom AppError
	if appErr, ok := err.(*exceptions.AppError); ok {
		// Log the error with context
		// logArgs := []interface{}{
		// 	"method", c.Method(),
		// 	"path", c.Path(),
		// 	"statusCode", appErr.StatusCode,
		// 	"code", appErr.Code,
		// 	"message", appErr.Message,
		// }
		// if appErr.Cause != nil {
		// 	logArgs = append(logArgs, "cause", appErr.Cause.Error())
		// }
		// if appErr.Details != nil && *appErr.Details != "" {
		// 	logArgs = append(logArgs, "details", *appErr.Details)
		// }

		// // Log based on status code severity
		// if appErr.StatusCode >= 500 {
		// 	slog.Error("Internal server error", logArgs...)
		// } else if appErr.StatusCode >= 400 {
		// 	slog.Warn("Client error", logArgs...)
		// } else {
		// 	slog.Info("Application error", logArgs...)
		// }

		// If Details contains JSON template data, render with template
		if appErr.Details != nil && *appErr.Details != "" {
			if tmpl := parseTemplateJSON(*appErr.Details); tmpl != nil {
				return ErrorWithTemplate(c, appErr.StatusCode, appErr.Message, tmpl)
			}
		}
		// Fallback: simple message
		return Error(c, appErr.StatusCode, appErr.Message)
	}

	// For unknown errors, log and return internal server error
	slog.Error("Unknown error occurred",
		"method", c.Method(),
		"path", c.Path(),
		"error", err.Error(),
	)
	return Error(c, 500, constants.MsgInternalServerError)
}

// parseTemplateJSON tries to unmarshal a JSON object into map[string]string
func parseTemplateJSON(s string) map[string]string {
	if s == "" {
		return nil
	}
	var m map[string]string
	if err := json.Unmarshal([]byte(s), &m); err != nil {
		return nil
	}
	return m
}
