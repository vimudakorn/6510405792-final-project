package types

// Behavior event codes (hardcoded). Used as event_code in behavior_score_events.

// User (customer) events — target_role = user
const (
	BehaviorEventCodeUserRiderDeliveryNoContact = "user_rider_delivery_no_contact" // -10
	BehaviorEventCodeUserRiderDeliveryNoPay     = "user_rider_delivery_no_pay"     // -15
	BehaviorEventCodeUserStorePickupNoShow      = "user_store_pickup_no_show"      // -10
	BehaviorEventCodeCustomerPickupLate         = "customer_pickup_late"           // -5
	BehaviorEventCodeUserStoreDeliveryNoPay     = "user_store_delivery_no_pay"     // -15
	BehaviorEventCodeOrderCompletedUser         = "order_completed_user"           // +3
	BehaviorEventCodeUserStoreNoContact         = "user_store_no_contact"          // -10
	// Canceled without behavior_event_code — penalizes the participant who canceled.
	BehaviorEventCodeOrderCanceledByUser  = "order_canceled_by_user"  // -5
	BehaviorEventCodeOrderCanceledByStore = "order_canceled_by_store" // -5
	BehaviorEventCodeOrderCanceledByRider = "order_canceled_by_rider" // -5
)

// Store events — target_role = store
const (
	BehaviorEventCodeStoreRiderWaitReadyTimeout     = "store_rider_wait_ready_timeout"     // -5
	BehaviorEventCodeStoreRiderNoContact            = "store_rider_no_contact"             // -10
	BehaviorEventCodeStoreCustomerWaitPickupTimeout = "store_customer_wait_pickup_timeout" // -5
	BehaviorEventCodeStoreCustomerWrongOrMissing    = "store_customer_wrong_or_missing"    // -10
	BehaviorEventCodeOrderCompletedStore            = "order_completed_store"              // +3
)

// Store cancel (delivery / preparing): penalizes rider — store reports cannot reach assigned rider.
const BehaviorEventCodeStoreDeliveryRiderNoContact = "store_delivery_rider_no_contact" // -10

// Rider events — target_role = rider
const (
	BehaviorEventCodeRiderPickupLate                = "rider_pickup_late"                   // -5
	BehaviorEventCodeRiderDeliveryLate              = "rider_delivery_late"                 // -5
	BehaviorEventCodeRiderStoreNoPay                = "rider_store_no_pay"                  // -15
	BehaviorEventCodeRiderStoreNoContactOrNoShow    = "rider_store_no_contact_or_no_show"   // -10
	BehaviorEventCodeRiderDeliveryLateOrNoShow      = "rider_delivery_late_or_no_show"      // -10
	BehaviorEventCodeOrderCompletedRider            = "order_completed_rider"               // +3
	BehaviorEventCodeRiderJobOfferTimeout           = "rider_job_offer_timeout"             // -5
	BehaviorEventCodeRiderNotReadyWithPendingOffers = "rider_not_ready_with_pending_offers" // -5
)

// BehaviorEventConfig holds target role and score delta for a behavior event type.
type BehaviorEventConfig struct {
	TargetRole RoleType
	ScoreDelta int64
}

// GetBehaviorEventConfig returns config for the given event code. Returns nil if code is unknown.
func GetBehaviorEventConfig(code string) *BehaviorEventConfig {
	configs := map[string]BehaviorEventConfig{
		// User
		BehaviorEventCodeUserRiderDeliveryNoContact: {TargetRole: RoleTypeUser, ScoreDelta: -10},
		BehaviorEventCodeUserRiderDeliveryNoPay:     {TargetRole: RoleTypeUser, ScoreDelta: -15},
		BehaviorEventCodeUserStorePickupNoShow:      {TargetRole: RoleTypeUser, ScoreDelta: -10},
		BehaviorEventCodeCustomerPickupLate:         {TargetRole: RoleTypeUser, ScoreDelta: -5},
		BehaviorEventCodeUserStoreDeliveryNoPay:     {TargetRole: RoleTypeUser, ScoreDelta: -15},
		BehaviorEventCodeUserStoreNoContact:         {TargetRole: RoleTypeUser, ScoreDelta: -10},
		BehaviorEventCodeOrderCompletedUser:         {TargetRole: RoleTypeUser, ScoreDelta: 3},
		BehaviorEventCodeOrderCanceledByUser:        {TargetRole: RoleTypeUser, ScoreDelta: -5},
		// Store
		BehaviorEventCodeStoreRiderWaitReadyTimeout:     {TargetRole: RoleTypeStore, ScoreDelta: -5},
		BehaviorEventCodeStoreRiderNoContact:            {TargetRole: RoleTypeStore, ScoreDelta: -10},
		BehaviorEventCodeStoreCustomerWaitPickupTimeout: {TargetRole: RoleTypeStore, ScoreDelta: -5},
		BehaviorEventCodeStoreCustomerWrongOrMissing:    {TargetRole: RoleTypeStore, ScoreDelta: -10},
		BehaviorEventCodeOrderCompletedStore:            {TargetRole: RoleTypeStore, ScoreDelta: 3},
		BehaviorEventCodeOrderCanceledByStore:           {TargetRole: RoleTypeStore, ScoreDelta: -5},
		BehaviorEventCodeStoreDeliveryRiderNoContact:    {TargetRole: RoleTypeRider, ScoreDelta: -10},
		// Rider
		BehaviorEventCodeRiderPickupLate:                {TargetRole: RoleTypeRider, ScoreDelta: -5},
		BehaviorEventCodeRiderDeliveryLate:              {TargetRole: RoleTypeRider, ScoreDelta: -5},
		BehaviorEventCodeRiderStoreNoPay:                {TargetRole: RoleTypeRider, ScoreDelta: -15},
		BehaviorEventCodeRiderStoreNoContactOrNoShow:    {TargetRole: RoleTypeRider, ScoreDelta: -10},
		BehaviorEventCodeRiderDeliveryLateOrNoShow:      {TargetRole: RoleTypeRider, ScoreDelta: -10},
		BehaviorEventCodeOrderCompletedRider:            {TargetRole: RoleTypeRider, ScoreDelta: 3},
		BehaviorEventCodeOrderCanceledByRider:           {TargetRole: RoleTypeRider, ScoreDelta: -5},
		BehaviorEventCodeRiderJobOfferTimeout:           {TargetRole: RoleTypeRider, ScoreDelta: -5},
		BehaviorEventCodeRiderNotReadyWithPendingOffers: {TargetRole: RoleTypeRider, ScoreDelta: -5},
	}
	if c, ok := configs[code]; ok {
		return &c
	}
	return nil
}

// behaviorEventDisplay holds human-readable copy for API / UI (Thai).
type behaviorEventDisplay struct {
	title       string
	description string
}

// behaviorEventDisplays maps event_code to display strings. Keys must match GetBehaviorEventConfig.
var behaviorEventDisplays = map[string]behaviorEventDisplay{
	BehaviorEventCodeUserRiderDeliveryNoContact: {
		title:       "ไม่สามารถติดต่อลูกค้าได้",
		description: "ไรเดอร์ติดต่อลูกค้าไม่ได้ระหว่างนำส่งอาหาร มีผลต่อคะแนนพฤติกรรมของลูกค้า",
	},
	BehaviorEventCodeUserRiderDeliveryNoPay: {
		title:       "ลูกค้าไม่ชำระเงิน",
		description: "ลูกค้าไม่ชำระเงินหลังรับมอบอาหาร (เช่น เก็บเงินปลายทาง)",
	},
	BehaviorEventCodeUserStorePickupNoShow: {
		title:       "ลูกค้าไม่มารับที่ร้าน",
		description: "ลูกค้าไม่มารับสินค้าตามนัดรับที่ร้าน",
	},
	BehaviorEventCodeCustomerPickupLate: {
		title:       "ลูกค้ามารับล่าช้า",
		description: "ลูกค้ามารับอาหารช้ากว่ากรอบเวลาที่ระบบกำหนดในคำสั่งซื้อแบบรับเอง",
	},
	BehaviorEventCodeUserStoreDeliveryNoPay: {
		title:       "ลูกค้าไม่ชำระเงิน",
		description: "ลูกค้าไม่ชำระค่าสินค้าหรือค่าส่งตามที่ตกลง",
	},
	BehaviorEventCodeUserStoreNoContact: {
		title:       "ไม่สามารถติดต่อลูกค้าได้",
		description: "ลูกค้าไม่สามารถติดต่อร้านค้าได้ขณะรอรับที่ร้าน",
	},
	BehaviorEventCodeOrderCompletedUser: {
		title:       "คำสั่งซื้อสำเร็จ",
		description: "คำสั่งซื้อเสร็จสมบูรณ์ ลูกค้าได้รับคะแนนพฤติกรรมเชิงบวก",
	},
	BehaviorEventCodeOrderCanceledByUser: {
		title:       "ยกเลิกคำสั่งซื้อ (ลูกค้า)",
		description: "ลูกค้ายกเลิกคำสั่งซื้อโดยไม่ระบุเหตุผลพฤติกรรม มีผลหักคะแนนพฤติกรรมของลูกค้า",
	},
	BehaviorEventCodeOrderCanceledByStore: {
		title:       "ยกเลิกคำสั่งซื้อ (ร้านค้า)",
		description: "ร้านค้ายกเลิกคำสั่งซื้อโดยไม่ระบุเหตุผลพฤติกรรม มีผลหักคะแนนพฤติกรรมของร้าน",
	},
	BehaviorEventCodeOrderCanceledByRider: {
		title:       "ยกเลิกคำสั่งซื้อ (ไรเดอร์)",
		description: "ไรเดอร์ยกเลิกคำสั่งซื้อโดยไม่ระบุเหตุผลพฤติกรรม มีผลหักคะแนนพฤติกรรมของไรเดอร์",
	},
	BehaviorEventCodeStoreRiderWaitReadyTimeout: {
		title:       "ร้านค้าเตรียมอาหารเกินเวลาที่กำหนด",
		description: "ร้านเตรียมอาหารหรือพร้อมมอบให้ไรเดอร์ช้าเกินเวลาที่เหมาะสม",
	},
	BehaviorEventCodeStoreRiderNoContact: {
		title:       "ไม่สามารถติดต่อร้านค้าได้",
		description: "ร้านไม่ติดต่อหรือไม่รับสายไรเดอร์เมื่อมารับอาหาร",
	},
	BehaviorEventCodeStoreCustomerWaitPickupTimeout: {
		title:       "ร้านค้าเตรียมอาหารเกินเวลาที่กำหนด",
		description: "เกี่ยวกับเวลารอรับที่ร้านที่กระทบการให้บริการของร้าน",
	},
	BehaviorEventCodeStoreCustomerWrongOrMissing: {
		title:       "สินค้าไม่ครบหรือขาด",
		description: "ร้านจัดอาหารไม่ตรงออเดอร์หรือขาดรายการที่สั่ง",
	},
	BehaviorEventCodeOrderCompletedStore: {
		title:       "คำสั่งซื้อสำเร็จ",
		description: "คำสั่งซื้อเสร็จสมบูรณ์ ร้านได้รับคะแนนพฤติกรรมเชิงบวก",
	},
	BehaviorEventCodeStoreDeliveryRiderNoContact: {
		title:       "ไม่สามารถติดต่อไรเดอร์ได้",
		description: "ร้านไม่สามารถติดต่อไรเดอร์ที่รับงานได้ขณะร้านเตรียมอาหาร (ยกเลิกคำสั่งซื้อ)",
	},
	BehaviorEventCodeRiderPickupLate: {
		title:       "ไรเดอร์รับอาหารล่าช้า",
		description: "ไรเดอร์มาถึงร้านหรือรับอาหารช้ากว่าที่กำหนด",
	},
	BehaviorEventCodeRiderDeliveryLate: {
		title:       "ไรเดอร์ส่งอาหารล่าช้า",
		description: "ไรเดอร์ใช้เวลานำส่งอาหารนานเกินกว่ากรอบเวลาที่ระบบกำหนด",
	},
	BehaviorEventCodeRiderStoreNoPay: {
		title:       "ไรเดอร์ไม่จ่ายเงินให้ร้าน",
		description: "ไรเดอร์ไม่ชำระค่าอาหารแก่ร้านตามที่กำหนด",
	},
	BehaviorEventCodeRiderStoreNoContactOrNoShow: {
		title:       "ติดต่อไรเดอร์ไม่ได้ขณะมารับที่ร้าน",
		description: "ร้านไม่สามารถติดต่อไรเดอร์ได้ในขั้นตอนรอรับอาหาร (picking_up)",
	},
	BehaviorEventCodeRiderDeliveryLateOrNoShow: {
		title:       "ส่งล่าช้าหรือไม่นำส่ง",
		description: "ลูกค้ารายงาน: ไรเดอร์นำส่งช้าหรือไม่ปรากฏตัวขณะสถานะกำลังจัดส่ง",
	},
	BehaviorEventCodeOrderCompletedRider: {
		title:       "คำสั่งซื้อสำเร็จ (ไรเดอร์)",
		description: "คำสั่งซื้อเสร็จสมบูรณ์ ไรเดอร์ได้รับคะแนนพฤติกรรมเชิงบวก",
	},
	BehaviorEventCodeRiderJobOfferTimeout: {
		title:       "หมดเวลารับงานที่ได้รับเสนอ",
		description: "ไรเดอร์ไม่ตอบรับงานภายในเวลาที่ระบบกำหนด",
	},
	BehaviorEventCodeRiderNotReadyWithPendingOffers: {
		title:       "ไรเดอร์เพิกเฉยงานที่รอการตอบรับ",
		description: "ตั้งสถานะไม่พร้อมรับงานขณะยังมีงานที่รอการตอบรับจากไรเดอร์",
	},
}

const behaviorEventUnknownTitle = "ไม่ทราบประเภท"

// GetBehaviorEventTitle returns a short Thai title for the event code, for tables and lists.
// Unknown codes return a fixed fallback title.
func GetBehaviorEventTitle(code string) string {
	if d, ok := behaviorEventDisplays[code]; ok {
		return d.title
	}
	return behaviorEventUnknownTitle
}

// GetBehaviorEventDescription returns a one-line Thai explanation. Unknown codes return an empty string.
func GetBehaviorEventDescription(code string) string {
	if d, ok := behaviorEventDisplays[code]; ok {
		return d.description
	}
	return ""
}

// Ban thresholds and restore score when ban expires.
const (
	BehaviorScoreBanThreshold      = 50 // when score drops below this, apply ban
	BehaviorScoreRestoreAfterBan   = 60 // set score to this when ban period ends
	BehaviorBanOccurrencePermanent = 9  // occurrence index 9 = permanent ban
)

// BehaviorBanDurationDays is the sequence of ban durations in days (occurrence 1 -> 1 day, 2 -> 3 days, ..., 8 -> 360 days; 9 = permanent).
var BehaviorBanDurationDays = []int{1, 3, 7, 14, 30, 90, 180, 360}
