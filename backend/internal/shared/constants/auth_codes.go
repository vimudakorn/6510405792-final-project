package constants

// Authentication Success Message
const (
	MsgLoginSuccess = "เข้าสู่ระบบสำเร็จ"
)

// Authentication Error Messages
const (
	MsgLoginInvalid    = "อีเมลหรือรหัสผ่านไม่ถูกต้อง"
	MsgAccountLocked   = "บัญชีถูกล็อก"
	MsgAccountDisabled = "บัญชีถูกปิดใช้งาน"
	MsgPasswordExpired = "รหัสผ่านหมดอายุ"
	MsgTooManyAttempts = "คุณได้ลอกหลายครั้ง กรุณาลองใหม่ภายหลัง"
	MsgMissingToken    = "ขาดการตรวจสอบสิทธิ์"
	MsgInvalidToken    = "การตรวจสอบสิทธิ์ไม่ถูกต้อง"
	MsgTokenExpired    = "การตรวจสอบสิทธิ์หมดอายุ"
	MsgSessionExpired  = "การเข้าถึงหน้านี้หมดอายุ กรุณาเข้าสู่ระบบใหม่อีกครั้ง"
)

// Google OAuth Error Messages
const (
	MsgGoogleAuthURLFailed       = "auth.google.auth_url_failed"
	MsgGoogleAuthFailed          = "auth.google.auth_failed"
	MsgGoogleEmailNotVerified    = "auth.google.email_not_verified"
	MsgGoogleIDTokenVerifyFailed = "Failed to verify Google ID token"
)
