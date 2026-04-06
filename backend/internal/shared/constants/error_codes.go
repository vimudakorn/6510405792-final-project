package constants

// Common Error Messages (i18n keys)
const (
	MsgInternalError       = "internal server error"
	MsgInternalServerError = "internal server error"
	MsgBadRequest          = "bad request error"
	MsgInvalidInput        = "error.bad_request"
	MsgUnauthorized        = "error.unauthorized"
	MsgForbidden           = "error.forbidden"
	MsgNotFound            = "error.not_found"
	MsgConflict            = "error.conflict"
	MsgValidationFailed    = "validation.invalid_request_format"
	MsgServiceUnavailable  = "error.service_unavailable"
	MsgTooManyRequests     = "error.too_many_requests"
	MsgOperationNotAllowed = "error.forbidden"

	// my msg code error
	MsgInvalidDayOfWeek     = "วันที่ระบุไม่อยู่ในรูปแบบที่กำหนด"
	MsgInvalidOpenCloseTime = "เวลาเปิด-ปิดไม่อยู่ในรูปแบบที่กำหนด"

	MsgInvalidBehaviorScoreQueryField = "เงื่อนไขค้นหา behavior score ไม่ถูกต้อง (field ไม่อยู่ในรายการที่อนุญาต)"
)
