package middleware

import (
	"encoding/json"
	"reflect"
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/validator"
)

// ValidationMiddleware creates a middleware that validates request body
func ValidationMiddleware(model interface{}) fiber.Handler {
	return func(c *fiber.Ctx) error {
		// Create a new instance of the model type
		modelType := reflect.TypeOf(model)
		if modelType.Kind() == reflect.Ptr {
			modelType = modelType.Elem()
		}
		newModel := reflect.New(modelType).Interface()

		// Parse request body
		if err := c.BodyParser(newModel); err != nil {
			return exceptions.NewBadRequestError(constants.MsgValidationFailed)
		}

		// Validate the parsed model
		if err := validator.ValidateStruct(newModel); err != nil {
			// Check if it's an undefined validation function error
			if strings.Contains(err.Error(), "Undefined validation function") {
				return exceptions.NewBadRequestError("รูปแบบคำขอไม่ถูกต้อง: validation function ไม่ถูกต้อง")
			}
			
			key, tmpl := validator.GetFirstValidationKeyAndTemplate(err)
			appErr := exceptions.NewBadRequestError(key)
			if tmpl != nil {
				// pack template as JSON in Details for centralized renderer
				if b, e := json.Marshal(tmpl); e == nil {
					s := string(b)
					appErr.Details = &s
				}
			}
			return appErr
		}

		// Store validated model in context for use in handler
		c.Locals("validatedModel", newModel)
		return c.Next()
	}
}

// ValidateAndBind is a helper function for handlers that need to validate and bind
func ValidateAndBind(c *fiber.Ctx, model interface{}) error {
	// Parse request body
	if err := c.BodyParser(model); err != nil {
		return exceptions.NewBadRequestError(constants.MsgValidationFailed)
	}

	// Validate the model
	if err := validator.ValidateStruct(model); err != nil {
		// Check if it's an undefined validation function error
		if strings.Contains(err.Error(), "Undefined validation function") {
			return exceptions.NewBadRequestError("รูปแบบคำขอไม่ถูกต้อง: validation function ไม่ถูกต้อง")
		}
		
		key, tmpl := validator.GetFirstValidationKeyAndTemplate(err)
		appErr := exceptions.NewBadRequestError(key)
		if tmpl != nil {
			if b, e := json.Marshal(tmpl); e == nil {
				s := string(b)
				appErr.Details = &s
			}
		}
		return appErr
	}

	return nil
}

// ValidateAndBindQuery binds query params to model and validates. Use for GET requests (e.g. recommendation with latitude, longitude).
func ValidateAndBindQuery(c *fiber.Ctx, model interface{}) error {
	if err := c.QueryParser(model); err != nil {
		return exceptions.NewBadRequestError(constants.MsgValidationFailed)
	}
	if err := validator.ValidateStruct(model); err != nil {
		if strings.Contains(err.Error(), "Undefined validation function") {
			return exceptions.NewBadRequestError("รูปแบบคำขอไม่ถูกต้อง: validation function ไม่ถูกต้อง")
		}
		key, tmpl := validator.GetFirstValidationKeyAndTemplate(err)
		appErr := exceptions.NewBadRequestError(key)
		if tmpl != nil {
			if b, e := json.Marshal(tmpl); e == nil {
				s := string(b)
				appErr.Details = &s
			}
		}
		return appErr
	}
	return nil
}
