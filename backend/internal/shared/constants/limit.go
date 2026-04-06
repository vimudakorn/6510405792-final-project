package constants

const (
	MaxQuantityPerOrder = 10

	MinRangeOfScoreReportBehavior = 0
	MaxRangeOfScoreReportBehavior = 5
)

const (
	MinRangeDistance    = 1
	MediumRangeDistance = 5
	HighRangeDistance   = 10

	PriceMinRangeDistance     = 10
	PriceMediumRangeDistance  = 15
	PriceHighRangeDistance    = 20
	PriceHighestRangeDistance = 30
)

// Delivery: rate-based pricing (distance_km * price_per_km), with optional minimum.
const (
	DeliveryPricePerKm = 5  // THB per km
	MinDeliveryFeeTHB  = 10 // minimum delivery fee (THB)
)
