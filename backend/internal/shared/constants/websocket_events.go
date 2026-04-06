package constants

// WebSocket Event Names
// Client Events (events that client emits to server)
const (
	// Client connection events
	EventHello      = "hello"
	EventDisconnect = "disconnect"

	// Role subscription events (for superapp)
	EventSubscribeRole   = "subscribe_role"
	EventUnsubscribeRole = "unsubscribe_role"

	// Order room events
	EventJoinOrderRoom       = "join_order_room"
	EventLeaveOrderRoom      = "leave_order_room"
	EventUpdateRiderLocation = "update_rider_location"

	// Rider ready events (client emits)
	EventRiderReady   = "rider_ready"
	EventRiderNotReady = "rider_not_ready"
)

// Server Events (events that server emits to client)
const (
	// Connection events
	EventWelcome       = "welcome"
	EventHelloResponse = "hello_response"
	EventError         = "error"

	// Role subscription events
	EventSubscribed   = "subscribed"
	EventUnsubscribed = "unsubscribed"

	// Order room events
	EventJoinedRoom = "joined_room"
	EventLeftRoom   = "left_room"

	// Order status events
	EventOrderTracking     = "order_tracking"
	EventOrderStatusUpdate = "order_status_update"
	EventRiderGPS          = "rider_gps"

	// Notification events
	EventNotificationPush   = "notification_push"
	EventNotificationCounts = "notification_counts"

	// Job offer (server emits to rider)
	EventJobOffer = "job_offer"

	// Rider ready error (server emits when rider_ready fails)
	EventRiderReadyError = "rider_ready_error"

	// Role-specific notification events (for superapp)
	EventStoreNotification = "store_notification"
	EventRiderNotification = "rider_notification"
	EventUserNotification  = "user_notification"
	EventAdminNotification = "admin_notification"
)
