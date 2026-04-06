package utils

import (
	"fmt"
	"reflect"
	"strings"
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
)

// BeanUtils provides utility functions for struct validation and manipulation
type BeanUtils struct{}

// NewBeanUtils creates a new BeanUtils instance
func NewBeanUtils() *BeanUtils {
	return &BeanUtils{}
}

// ValidationRule represents a validation rule for a field
type ValidationRule struct {
	Field     string
	Required  bool
	MinLength int
	MaxLength int
	Pattern   string
	Custom    func(interface{}) error
}

// FieldInfo contains information about a struct field
type FieldInfo struct {
	Name    string
	Type    string
	Value   interface{}
	Tag     string
	IsEmpty bool
	IsNil   bool
	IsZero  bool
}

// IsEmpty checks if a value is considered empty
func (bu *BeanUtils) IsEmpty(value interface{}) bool {
	if value == nil {
		return true
	}

	v := reflect.ValueOf(value)
	switch v.Kind() {
	case reflect.String:
		return strings.TrimSpace(v.String()) == ""
	case reflect.Slice, reflect.Map, reflect.Array:
		return v.Len() == 0
	case reflect.Ptr, reflect.Interface:
		return v.IsNil()
	case reflect.Invalid:
		return true
	default:
		return v.IsZero()
	}
}

// IsNil checks if a value is nil
func (bu *BeanUtils) IsNil(value interface{}) bool {
	if value == nil {
		return true
	}

	v := reflect.ValueOf(value)
	switch v.Kind() {
	case reflect.Ptr, reflect.Interface, reflect.Slice, reflect.Map, reflect.Chan, reflect.Func:
		return v.IsNil()
	default:
		return false
	}
}

// IsZero checks if a value is the zero value for its type
func (bu *BeanUtils) IsZero(value interface{}) bool {
	if value == nil {
		return true
	}

	v := reflect.ValueOf(value)
	return v.IsZero()
}

// GetFieldInfo extracts information about all fields in a struct
func (bu *BeanUtils) GetFieldInfo(obj interface{}) ([]FieldInfo, error) {
	if obj == nil {
		return nil, exceptions.NewBadRequestError("Object cannot be nil")
	}

	v := reflect.ValueOf(obj)
	if v.Kind() == reflect.Ptr {
		v = v.Elem()
	}

	if v.Kind() != reflect.Struct {
		return nil, exceptions.NewBadRequestError("Object must be a struct")
	}

	t := v.Type()
	var fields []FieldInfo

	for i := 0; i < v.NumField(); i++ {
		field := v.Field(i)
		fieldType := t.Field(i)

		// Skip unexported fields
		if !field.CanInterface() {
			continue
		}

		fieldValue := field.Interface()
		fieldInfo := FieldInfo{
			Name:    fieldType.Name,
			Type:    fieldType.Type.String(),
			Value:   fieldValue,
			Tag:     string(fieldType.Tag),
			IsEmpty: bu.IsEmpty(fieldValue),
			IsNil:   bu.IsNil(fieldValue),
			IsZero:  bu.IsZero(fieldValue),
		}

		fields = append(fields, fieldInfo)
	}

	return fields, nil
}

// GetFieldValue gets the value of a specific field from a struct
func (bu *BeanUtils) GetFieldValue(obj interface{}, fieldName string) (interface{}, error) {
	if obj == nil {
		return nil, exceptions.NewBadRequestError("Object cannot be nil")
	}

	v := reflect.ValueOf(obj)
	if v.Kind() == reflect.Ptr {
		v = v.Elem()
	}

	if v.Kind() != reflect.Struct {
		return nil, exceptions.NewBadRequestError("Object must be a struct")
	}

	field := v.FieldByName(fieldName)
	if !field.IsValid() {
		return nil, exceptions.NewNotFoundError(fmt.Sprintf("Field '%s' not found", fieldName))
	}

	if !field.CanInterface() {
		return nil, exceptions.NewBadRequestError(fmt.Sprintf("Field '%s' is not accessible", fieldName))
	}

	return field.Interface(), nil
}

// SetFieldValue sets the value of a specific field in a struct
func (bu *BeanUtils) SetFieldValue(obj interface{}, fieldName string, value interface{}) error {
	if obj == nil {
		return exceptions.NewBadRequestError("Object cannot be nil")
	}

	v := reflect.ValueOf(obj)
	if v.Kind() != reflect.Ptr {
		return exceptions.NewBadRequestError("Object must be a pointer to struct")
	}

	v = v.Elem()
	if v.Kind() != reflect.Struct {
		return exceptions.NewBadRequestError("Object must be a pointer to struct")
	}

	field := v.FieldByName(fieldName)
	if !field.IsValid() {
		return exceptions.NewNotFoundError(fmt.Sprintf("Field '%s' not found", fieldName))
	}

	if !field.CanSet() {
		return exceptions.NewBadRequestError(fmt.Sprintf("Field '%s' cannot be set", fieldName))
	}

	fieldValue := reflect.ValueOf(value)
	if !fieldValue.Type().AssignableTo(field.Type()) {
		return exceptions.NewBadRequestError(fmt.Sprintf("Value type %s is not assignable to field type %s",
			fieldValue.Type(), field.Type()))
	}

	field.Set(fieldValue)
	return nil
}

// ValidateStruct validates a struct against a set of validation rules
func (bu *BeanUtils) ValidateStruct(obj interface{}, rules []ValidationRule) error {
	if obj == nil {
		return exceptions.NewBadRequestError("Object cannot be nil")
	}

	v := reflect.ValueOf(obj)
	if v.Kind() == reflect.Ptr {
		v = v.Elem()
	}

	if v.Kind() != reflect.Struct {
		return exceptions.NewBadRequestError("Object must be a struct")
	}

	for _, rule := range rules {
		field := v.FieldByName(rule.Field)
		if !field.IsValid() {
			continue // Skip validation for non-existent fields
		}

		if !field.CanInterface() {
			continue // Skip validation for non-accessible fields
		}

		fieldValue := field.Interface()

		// Check required validation
		if rule.Required && bu.IsEmpty(fieldValue) {
			return exceptions.NewBadRequestError(fmt.Sprintf("Field '%s' is required", rule.Field))
		}

		// Skip other validations if field is empty and not required
		if bu.IsEmpty(fieldValue) && !rule.Required {
			continue
		}

		// Check string length validations
		if field.Kind() == reflect.String {
			strValue := field.String()
			if rule.MinLength > 0 && len(strValue) < rule.MinLength {
				return exceptions.NewBadRequestError(fmt.Sprintf("Field '%s' must be at least %d characters long",
					rule.Field, rule.MinLength))
			}
			if rule.MaxLength > 0 && len(strValue) > rule.MaxLength {
				return exceptions.NewBadRequestError(fmt.Sprintf("Field '%s' must not exceed %d characters",
					rule.Field, rule.MaxLength))
			}
		}

		// Check custom validation
		if rule.Custom != nil {
			if err := rule.Custom(fieldValue); err != nil {
				return err
			}
		}
	}

	return nil
}

// CopyProperties copies properties from source to destination struct
func (bu *BeanUtils) CopyProperties(src, dst interface{}) error {
	if src == nil || dst == nil {
		return exceptions.NewBadRequestError("Source and destination cannot be nil")
	}

	srcValue := reflect.ValueOf(src)
	dstValue := reflect.ValueOf(dst)

	if srcValue.Kind() == reflect.Ptr {
		srcValue = srcValue.Elem()
	}

	if dstValue.Kind() != reflect.Ptr {
		return exceptions.NewBadRequestError("Destination must be a pointer")
	}
	dstValue = dstValue.Elem()

	if srcValue.Kind() != reflect.Struct || dstValue.Kind() != reflect.Struct {
		return exceptions.NewBadRequestError("Both source and destination must be structs")
	}

	srcType := srcValue.Type()

	for i := 0; i < srcValue.NumField(); i++ {
		srcField := srcValue.Field(i)
		srcFieldType := srcType.Field(i)

		// Skip unexported fields
		if !srcField.CanInterface() {
			continue
		}

		// Find corresponding field in destination
		dstField := dstValue.FieldByName(srcFieldType.Name)
		if !dstField.IsValid() || !dstField.CanSet() {
			continue
		}

		// Check if types are compatible
		if srcField.Type().AssignableTo(dstField.Type()) {
			dstField.Set(srcField)
		}
	}

	return nil
}

// HasField checks if a struct has a specific field
func (bu *BeanUtils) HasField(obj interface{}, fieldName string) bool {
	if obj == nil {
		return false
	}

	v := reflect.ValueOf(obj)
	if v.Kind() == reflect.Ptr {
		v = v.Elem()
	}

	if v.Kind() != reflect.Struct {
		return false
	}

	field := v.FieldByName(fieldName)
	return field.IsValid()
}

// GetFieldType returns the type of a specific field
func (bu *BeanUtils) GetFieldType(obj interface{}, fieldName string) (string, error) {
	if obj == nil {
		return "", exceptions.NewBadRequestError("Object cannot be nil")
	}

	v := reflect.ValueOf(obj)
	if v.Kind() == reflect.Ptr {
		v = v.Elem()
	}

	if v.Kind() != reflect.Struct {
		return "", exceptions.NewBadRequestError("Object must be a struct")
	}

	t := v.Type()
	field, found := t.FieldByName(fieldName)
	if !found {
		return "", exceptions.NewNotFoundError(fmt.Sprintf("Field '%s' not found", fieldName))
	}

	return field.Type.String(), nil
}

// GetFieldTag returns the tag of a specific field
func (bu *BeanUtils) GetFieldTag(obj interface{}, fieldName string, tagName string) (string, error) {
	if obj == nil {
		return "", exceptions.NewBadRequestError("Object cannot be nil")
	}

	v := reflect.ValueOf(obj)
	if v.Kind() == reflect.Ptr {
		v = v.Elem()
	}

	if v.Kind() != reflect.Struct {
		return "", exceptions.NewBadRequestError("Object must be a struct")
	}

	t := v.Type()
	field, found := t.FieldByName(fieldName)
	if !found {
		return "", exceptions.NewNotFoundError(fmt.Sprintf("Field '%s' not found", fieldName))
	}

	return field.Tag.Get(tagName), nil
}

// IsStructEmpty checks if all fields in a struct are empty
func (bu *BeanUtils) IsStructEmpty(obj interface{}) bool {
	if obj == nil {
		return true
	}

	v := reflect.ValueOf(obj)
	if v.Kind() == reflect.Ptr {
		if v.IsNil() {
			return true
		}
		v = v.Elem()
	}

	if v.Kind() != reflect.Struct {
		return bu.IsEmpty(obj)
	}

	for i := 0; i < v.NumField(); i++ {
		field := v.Field(i)
		if field.CanInterface() && !bu.IsEmpty(field.Interface()) {
			return false
		}
	}

	return true
}

// CompareStructs compares two structs and returns the differences
func (bu *BeanUtils) CompareStructs(obj1, obj2 interface{}) (map[string]interface{}, error) {
	if obj1 == nil || obj2 == nil {
		return nil, exceptions.NewBadRequestError("Objects cannot be nil")
	}

	v1 := reflect.ValueOf(obj1)
	v2 := reflect.ValueOf(obj2)

	if v1.Kind() == reflect.Ptr {
		v1 = v1.Elem()
	}
	if v2.Kind() == reflect.Ptr {
		v2 = v2.Elem()
	}

	if v1.Kind() != reflect.Struct || v2.Kind() != reflect.Struct {
		return nil, exceptions.NewBadRequestError("Both objects must be structs")
	}

	if v1.Type() != v2.Type() {
		return nil, exceptions.NewBadRequestError("Objects must be of the same type")
	}

	differences := make(map[string]interface{})
	t := v1.Type()

	for i := 0; i < v1.NumField(); i++ {
		field1 := v1.Field(i)
		field2 := v2.Field(i)
		fieldType := t.Field(i)

		if !field1.CanInterface() || !field2.CanInterface() {
			continue
		}

		value1 := field1.Interface()
		value2 := field2.Interface()

		if !reflect.DeepEqual(value1, value2) {
			differences[fieldType.Name] = map[string]interface{}{
				"old": value1,
				"new": value2,
			}
		}
	}

	return differences, nil
}

// SetTimestamps sets common timestamp fields (CreatedAt, UpdatedAt) in a struct
func (bu *BeanUtils) SetTimestamps(obj interface{}, isUpdate bool) error {
	if obj == nil {
		return exceptions.NewBadRequestError("Object cannot be nil")
	}

	v := reflect.ValueOf(obj)
	if v.Kind() != reflect.Ptr {
		return exceptions.NewBadRequestError("Object must be a pointer to struct")
	}

	v = v.Elem()
	if v.Kind() != reflect.Struct {
		return exceptions.NewBadRequestError("Object must be a pointer to struct")
	}

	now := time.Now()

	// Set CreatedAt if it's a new record and field exists
	if !isUpdate {
		if createdAtField := v.FieldByName("CreatedAt"); createdAtField.IsValid() && createdAtField.CanSet() {
			if createdAtField.Type() == reflect.TypeOf(time.Time{}) {
				createdAtField.Set(reflect.ValueOf(now))
			}
		}
	}

	// Always set UpdatedAt if field exists
	if updatedAtField := v.FieldByName("UpdatedAt"); updatedAtField.IsValid() && updatedAtField.CanSet() {
		if updatedAtField.Type() == reflect.TypeOf(time.Time{}) {
			updatedAtField.Set(reflect.ValueOf(now))
		}
	}

	return nil
}
