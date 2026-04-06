package constants

const (
	MsgOrderCreatedSuccess = "สร้างคำสั่งซื้อสำเร็จ"
	MsgOrderUpdatedSuccess = "แก้ไขคำสั่งซื้อสำเร็จ"
	MsgOrderDeletedSuccess = "ลบคำสั่งซื้อสำเร็จ"
	MsgOrderStatusUpdated  = "อัปเดตสถานะคำสั่งซื้อสำเร็จ"
)

const (
	MsgOrderNotFound      = "ไม่พบคำสั่งซื้อ"
	MsgOrderCannotFound   = "ไม่สามารถค้นหาคำสั่งซื้อได้"
	MsgInvalidOrderID     = "คำสั่งซื้อไม่อยู่ในรูปแบบที่กำหนด"
	MsgInvalidOrderStatus = "สถานะคำสั่งซื้อไม่ถูกต้อง"

	MsgOrderCreatedFail      = "สร้างคำสั่งซื้อไม่สำเร็จ"
	MsgOrderUpdatedFail      = "แก้ไขคำสั่งซื้อไม่สำเร็จ"
	MsgOrderDeletedFail      = "ลบคำสั่งซื้อไม่สำเร็จ"
	MsgOrderStatusUpdateFail = "ไม่สามารถอัปเดตสถานะคำสั่งซื้อได้"

	MsgRiderLocationCompletedCanceled = "ไม่สามารถอัปเดตตำแหน่งได้เมื่อออเดอร์เสร็จสิ้นหรือยกเลิกแล้ว"

	MsgOrderIDCreatedFail = "ไอดีคำสั่งซื้อสร้างไม่สำเร็จ"

	MsgOrderPermissionFailed = "ไม่มีสิทธิ์ค้นหารายการคำสั่งซื้อได้"

	MsgFindOrdersFailed  = "ไม่สามารถค้นหารายการคำสั่งซื้อได้"
	MsgOrderAlreadyExist = "พบคำสั่งซื้อนี้อยู่แล้ว"

	MsgTotalQuantityIsInvalid = "ปริมาณสั่งซื้อสินค้าต่อคำสั่งซื้อไม่อยู่ในปริมาณที่กำหนด"

	MsgInvalidCancelBehaviorCode       = "รหัสพฤติกรรมสำหรับการยกเลิกไม่ถูกต้อง"
	MsgCancelBehaviorForbiddenForRole  = "ไม่สามารถใช้รหัสพฤติกรรมนี้กับบทบาทของคุณได้"
	MsgCancelBehaviorOrderMismatch     = "รหัสพฤติกรรมไม่สอดคล้องกับประเภทคำสั่งซื้อหรือการมอบหมายไรเดอร์"

	MsgOrderCancelTypeRequired       = "เมื่อยกเลิกโดยไม่ระบุรหัสพฤติกรรม ต้องระบุ type เป็น store หรือ rider"
	MsgOrderCancelTypeRiderStoreOnly = "type ต้องเป็น store หรือ rider เท่านั้น"
	MsgOrderCancelTypeForbidden      = "ไม่สามารถยกเลิกในบทบาทที่ระบุใน type ได้"

	MsgOrderBehaviorReportInvalid   = "รหัสพฤติกรรมสำหรับการรายงานไม่ถูกต้อง"
	MsgOrderBehaviorReportBadStatus = "ไม่สามารถรายงานพฤติกรรมได้เมื่อคำสั่งซื้อถูกยกเลิกแล้ว"

	MsgOrderBehaviorReportNotParticipant     = "ไม่มีสิทธิ์รายงานพฤติกรรมสำหรับคำสั่งซื้อนี้"
	MsgOrderBehaviorReportWrongRoleForCode   = "รหัสพฤติกรรมนี้ใช้ไม่ได้กับบทบาทของคุณ"
	MsgOrderBehaviorReportOrderStateMismatch = "สถานะหรือประเภทคำสั่งซื้อไม่สอดคล้องกับรหัสพฤติกรรมนี้"

	MsgOrderBehaviorFieldsOnlyOnCancel     = "behavior_event_code และ comment ใช้ได้เฉพาะเมื่อยกเลิกคำสั่งซื้อเท่านั้น"
	MsgOrderBehaviorCommentTooLong         = "ข้อความเหตุผลยาวเกินที่กำหนด"
	MsgOrderBehaviorCommentRequiresCode    = "ต้องระบุ behavior_event_code เมื่อมี comment"
	MsgOrderBehaviorEventsPermissionFailed = "ไม่มีสิทธิ์ดูประวัติพฤติกรรมของคำสั่งซื้อนี้"

	MsgOrderBehaviorOptionsTypeInvalid          = "ต้องระบุ query type เป็น store หรือ rider"
	MsgOrderBehaviorReportOptionsTypeInvalid    = "ต้องระบุ query type เป็น user หรือ store"
	MsgOrderBehaviorOptionsParticipantMismatch  = "ไม่มีสิทธิ์ขอตัวเลือกพฤติกรรมในบทบาทที่ระบุสำหรับคำสั่งซื้อนี้"
)

// MaxOrderBehaviorCommentRunes is the max length (runes) for cancel/report behavior comments.
const MaxOrderBehaviorCommentRunes = 2000
