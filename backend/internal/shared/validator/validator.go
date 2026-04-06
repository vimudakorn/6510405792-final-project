package validator

import (
	"fmt"
	"reflect"
	"regexp"
	"strings"

	"github.com/go-playground/validator"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

var Validator *validator.Validate

func init() {
	Validator = validator.New()

	// Register custom validators
	Validator.RegisterValidation("password", validatePassword)
	Validator.RegisterValidation("email_domain", validateEmailDomain)
	Validator.RegisterValidation("gender", validateGender)
	Validator.RegisterValidation("payment_type", validatePaymentType)
	Validator.RegisterValidation("order_status", validateOrderStatus)
	Validator.RegisterValidation("store_type", validateStoreType)
	Validator.RegisterValidation("store_status", validateStoreStatus)
	Validator.RegisterValidation("address_label", validateAddressLabel)
	Validator.RegisterValidation("transport_type", validateTransportType)

	// Use json tag as field name in errors
	Validator.RegisterTagNameFunc(func(fld reflect.StructField) string {
		jsonTag := fld.Tag.Get("json")
		if jsonTag == "-" || jsonTag == "" {
			return fld.Name
		}
		// strip options like omitempty
		name := strings.Split(jsonTag, ",")[0]
		if name == "" {
			return fld.Name
		}
		return name
	})
}

// Custom password validation
func validatePassword(fl validator.FieldLevel) bool {
	password := fl.Field().String()

	// Password rules:
	// - At least 8 characters
	// - At least 1 uppercase letter
	// - At least 1 lowercase letter
	// - At least 1 number
	// - At least 1 special character
	if len(password) < 8 {
		return false
	}

	hasUpper := regexp.MustCompile(`[A-Z]`).MatchString(password)
	hasLower := regexp.MustCompile(`[a-z]`).MatchString(password)
	hasNumber := regexp.MustCompile(`[0-9]`).MatchString(password)
	hasSpecial := regexp.MustCompile(`[!@#$%^&*()_+\-=\[\]{};':"\\|,.<>\/?]`).MatchString(password)

	return hasUpper && hasLower && hasNumber && hasSpecial
}

// Custom email domain validation (optional)
func validateEmailDomain(fl validator.FieldLevel) bool {
	email := fl.Field().String()

	// Check if email contains common domains
	allowedDomains := []string{"gmail.com", "yahoo.com", "hotmail.com", "outlook.com", "company.com"}

	for _, domain := range allowedDomains {
		if strings.HasSuffix(strings.ToLower(email), "@"+domain) {
			return true
		}
	}

	return false
}

// Custom gender validation
func validateGender(fl validator.FieldLevel) bool {
	field := fl.Field()
	if field.Kind() == reflect.Ptr {
		if field.IsNil() {
			return true
		}
		field = field.Elem()
	}
	gender := field.String()
	return types.GenderType(gender).IsValid()
}

// Custom payment type validation
func validatePaymentType(fl validator.FieldLevel) bool {
	paymentType := fl.Field().String()
	return types.PaymentType(paymentType).IsValid()
}

// Custom order status validation
func validateOrderStatus(fl validator.FieldLevel) bool {
	status := fl.Field().String()
	return types.OrderStatusType(status).IsValid()
}

// Custom store type validation
func validateStoreType(fl validator.FieldLevel) bool {
	storeType := fl.Field().String()
	return types.StoreType(storeType).IsValid()
}

// Custom store status validation
func validateStoreStatus(fl validator.FieldLevel) bool {
	status := fl.Field().String()
	return types.StoreStatus(status).IsValid()
}

// Custom address label validation
func validateAddressLabel(fl validator.FieldLevel) bool {
	field := fl.Field()

	// Handle pointer types
	if field.Kind() == reflect.Ptr {
		if field.IsNil() {
			// nil is valid when using omitempty
			return true
		}
		field = field.Elem()
	}

	label := field.String()
	return types.AddressLabelType(label).IsValid()
}

// Custom transport type validation
func validateTransportType(fl validator.FieldLevel) bool {
	field := fl.Field()

	// Handle pointer types
	if field.Kind() == reflect.Ptr {
		if field.IsNil() {
			return false
		}
		field = field.Elem()
	}

	transportType := field.String()
	return types.TransportType(transportType).IsValid()
}

// GetValidationError returns localized validation errors
func GetValidationError(err error) map[string]string {
	errors := make(map[string]string)

	if validationErrors, ok := err.(validator.ValidationErrors); ok {
		for _, e := range validationErrors {
			field := strings.ToLower(e.Field())

			switch e.Tag() {
			case "required":
				errors[field] = constants.MsgBadRequest
			case "min":
				errors[field] = constants.MsgBadRequest
			case "max":
				errors[field] = constants.MsgBadRequest
			default:
				errors[field] = constants.MsgBadRequest
			}
		}
	}

	return errors
}

// Legacy function for backward compatibility (without i18n)
func GetValidationErrorLegacy(err error) map[string]string {
	errors := make(map[string]string)

	if validationErrors, ok := err.(validator.ValidationErrors); ok {
		for _, e := range validationErrors {
			field := strings.ToLower(e.Field())

			switch e.Tag() {
			case "required":
				errors[field] = fmt.Sprintf("%s is required", field)
			case "email":
				errors[field] = "Invalid email format"
			case "password":
				errors[field] = "Password must be at least 8 characters with uppercase, lowercase, number, and special character"
			case "email_domain":
				errors[field] = "Email domain is not allowed"
			case "min":
				errors[field] = fmt.Sprintf("%s must be at least %s characters", field, e.Param())
			case "max":
				errors[field] = fmt.Sprintf("%s must be at most %s characters", field, e.Param())
			default:
				errors[field] = fmt.Sprintf("%s is invalid", field)
			}
		}
	}

	return errors
}

// ValidateStruct is a helper function to validate any struct
func ValidateStruct(s interface{}) error {
	return Validator.Struct(s)
}

// GetFirstValidationKeyAndTemplate maps the first validation error to a Thai message
func GetFirstValidationKeyAndTemplate(err error) (string, map[string]string) {
	if validationErrors, ok := err.(validator.ValidationErrors); ok {
		if len(validationErrors) > 0 {
			e := validationErrors[0]
			field := e.Field()
			switch e.Tag() {
			case "required":
				return fmt.Sprintf("ขาดฟิลด์: %s", field), nil
			case "email":
				return fmt.Sprintf("รูปแบบอีเมลไม่ถูกต้อง: %s", field), nil
			case "password":
				return fmt.Sprintf("รหัสผ่านไม่แข็งแรงพอ: %s (ต้องมีอย่างน้อย 8 ตัวอักษร พิมพ์ใหญ่ พิมพ์เล็ก ตัวเลข และอักขระพิเศษ)", field), nil
			case "email_domain":
				return fmt.Sprintf("โดเมนอีเมลไม่อนุญาต: %s", field), nil
			case "gender":
				return fmt.Sprintf("ค่าเพศไม่ถูกต้อง: %s", field), nil
			case "payment_type":
				return fmt.Sprintf("ประเภทการชำระเงินไม่ถูกต้อง: %s", field), nil
			case "order_status":
				return fmt.Sprintf("สถานะคำสั่งซื้อไม่ถูกต้อง: %s", field), nil
			case "store_type":
				return fmt.Sprintf("ประเภทร้านค้าไม่ถูกต้อง: %s", field), nil
			case "store_status":
				return fmt.Sprintf("สถานะร้านค้าไม่ถูกต้อง: %s", field), nil
			case "address_label":
				return fmt.Sprintf("ป้ายกำกับที่อยู่ไม่ถูกต้อง: %s (ต้องเป็น home, work หรือ other)", field), nil
			case "transport_type":
				return fmt.Sprintf("ประเภทการขนส่งไม่ถูกต้อง: %s (ต้องเป็น delivery หรือ pickup)", field), nil
			case "min":
				return fmt.Sprintf("ความยาวขั้นต่ำไม่พอ: %s (ต้องมีอย่างน้อย %s ตัวอักษร)", field, e.Param()), nil
			case "max":
				return fmt.Sprintf("ความยาวเกินกำหนด: %s (ต้องไม่เกิน %s ตัวอักษร)", field, e.Param()), nil
			default:
				return fmt.Sprintf("ฟิลด์ไม่ถูกต้อง: %s", field), nil
			}
		}
	}
	return "รูปแบบคำขอไม่ถูกต้อง", nil
}
