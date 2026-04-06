package constants

import (
	"fmt"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

// In-app notification type values (JSON "type" field) for clients.
const (
	NotifTypeOrderStatus       = "order_status"
	NotifTypeRegistrationStore = "registration_store"
	NotifTypeRegistrationRider = "registration_rider"
	NotifTypeVerifyStore       = "verify_store"
	NotifTypeVerifyRider       = "verify_rider"
)

// Client navigation routes for notifications.
const (
	NotifRouteAdminStores = "/admin/stores"
	NotifRouteAdminRiders = "/admin/riders"
	NotifRouteStoreInfo   = "/store/info"
	NotifRouteRiderInfo   = "/rider/info"
)

// Thai copy for registration / verification notifications.
const (
	NotifTitleRegistrationStore = "มีร้านค้าสมัครใหม่"
	NotifTitleRegistrationRider = "มีไรเดอร์สมัครใหม่"
	NotifTitleVerifyStore       = "ยืนยันร้านค้าแล้ว"
	NotifTitleVerifyRider       = "ยืนยันตัวตนไรเดอร์แล้ว"
)

func NotifBodyRegistrationStore(storeName string) string {
	return fmt.Sprintf("ร้าน \"%s\" ส่งคำขอเปิดร้าน รอการตรวจสอบจากผู้ดูแล", storeName)
}

func NotifBodyRegistrationRider(fullName string) string {
	return fmt.Sprintf("ไรเดอร์ %s ส่งเอกสารสมัคร รอการตรวจสอบจากผู้ดูแล", fullName)
}

const (
	NotifBodyVerifyStore = "ร้านของคุณได้รับการยืนยันจากผู้ดูแลแล้ว สามารถใช้งานฟีเจอร์ร้านได้ตามปกติ"
	NotifBodyVerifyRider = "บัญชีไรเดอร์ของคุณได้รับการยืนยันจากผู้ดูแลแล้ว"
)

// Thai copy for order_status notifications.
const (
	NotifTitleOrderCreated       = "คำสั่งซื้อใหม่"
	NotifBodyOrderCreatedUser    = "ส่งคำสั่งซื้อเรียบร้อยแล้ว"
	NotifBodyOrderCreatedStore   = "มีคำสั่งซื้อใหม่เข้ามาที่ร้านของคุณ"
	NotifTitleOrderStatusUpdated = "อัปเดตสถานะคำสั่งซื้อ"
)

func NotifBodyOrderStatusUpdated(storeName, statusTH string) string {
	if storeName == "" {
		return fmt.Sprintf("สถานะคำสั่งซื้อเปลี่ยนเป็น %s", statusTH)
	}
	return fmt.Sprintf("ร้าน %s: สถานะคำสั่งซื้อเปลี่ยนเป็น %s", storeName, statusTH)
}

// OrderStatusLabelTH maps order status enums to short Thai labels for user-visible notification text.
func OrderStatusLabelTH(s types.OrderStatusType) string {
	switch s {
	case types.OrderStatusTypePending:
		return "รอร้านยืนยัน"
	case types.OrderStatusTypeFinding:
		return "กำลังหาไรเดอร์"
	case types.OrderStatusTypePreparing:
		return "กำลังเตรียมอาหาร"
	case types.OrderStatusTypePickingUp:
		return "พร้อมให้มารับ"
	case types.OrderStatusTypeDelivering:
		return "กำลังจัดส่ง"
	case types.OrderStatusTypeArrived:
		return "ถึงจุดหมายแล้ว"
	case types.OrderStatusTypeCompleted:
		return "สำเร็จ"
	case types.OrderStatusTypeCanceled:
		return "ยกเลิก"
	default:
		return string(s)
	}
}
