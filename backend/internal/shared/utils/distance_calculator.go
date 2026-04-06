package utils

import (
	"fmt"
	"math"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

// KmPerDegLat is approximate km per degree latitude (for bounding-box deltas).
const KmPerDegLat = 111.0

// BoundingBoxDeltas returns (deltaLat, deltaLong) in degrees for a box of radiusKm around (lat, _).
// deltaLat is capped at 90 (full pole-to-pole). deltaLong is capped at 180 (full circle) to allow
// large radii (e.g. 9999 km) to cover a wide area; only near poles would cos(lat) make deltaLong excessive.
func BoundingBoxDeltas(lat, radiusKm float64) (deltaLat, deltaLong float64) {
	deltaLat = radiusKm / KmPerDegLat
	if deltaLat > 90 {
		deltaLat = 90
	}
	cosLat := math.Cos(lat * math.Pi / 180)
	if cosLat <= 1e-9 {
		cosLat = 1e-9
	}
	deltaLong = radiusKm / (KmPerDegLat * cosLat)
	if deltaLong > 180 {
		deltaLong = 180
	}
	return deltaLat, deltaLong
}

// Distance in kilometers
func CalculateDistance(lat1, lon1, lat2, lon2 float64) float64 {
	const earthRadiusKm = 6371.0

	dLat := degreesToRadians(lat2 - lat1)
	dLon := degreesToRadians(lon2 - lon1)

	a := math.Sin(dLat/2)*math.Sin(dLat/2) +
		math.Cos(degreesToRadians(lat1))*
			math.Cos(degreesToRadians(lat2))*
			math.Sin(dLon/2)*math.Sin(dLon/2)

	c := 2 * math.Atan2(math.Sqrt(a), math.Sqrt(1-a))

	return earthRadiusKm * c
}

func degreesToRadians(deg float64) float64 {
	return deg * math.Pi / 180
}

// CalculateDeliveryPrice returns delivery fee (THB) from distance: distance_km * price_per_km, with a minimum fee.
func CalculateDeliveryPrice(distanceKm float64) float64 {
	if distanceKm <= 0 {
		return constants.MinDeliveryFeeTHB
	}
	price := distanceKm * float64(constants.DeliveryPricePerKm)
	if price < constants.MinDeliveryFeeTHB {
		return float64(constants.MinDeliveryFeeTHB)
	}
	return price
}

// HaversineDistanceExprPG returns a PostgreSQL SQL expression for great-circle distance in km between:
// - the point (lat, long) passed as bound parameters and
// - the columns latCol and longCol (e.g. "latitude", "longitude" or "stores.latitude", "stores.longitude").
//
// Use this in raw SQL for ORDER BY distance or WHERE distance <= ?.
// Bind 10 parameters in this order: lat, lat, lat, long, long, lat, lat, lat, long, long.
func HaversineDistanceExprPG(latCol, longCol string) string {
	const tmpl = `(6371 * 2 * atan2(
  sqrt( sin((%[1]s*0.017453292519943295 - ?*0.017453292519943295)/2)*sin((%[1]s*0.017453292519943295 - ?*0.017453292519943295)/2)
      + cos(?*0.017453292519943295)*cos(%[1]s*0.017453292519943295)*sin((%[2]s*0.017453292519943295 - ?*0.017453292519943295)/2)*sin((%[2]s*0.017453292519943295 - ?*0.017453292519943295)/2) ),
  sqrt( 1 - ( sin((%[1]s*0.017453292519943295 - ?*0.017453292519943295)/2)*sin((%[1]s*0.017453292519943295 - ?*0.017453292519943295)/2)
      + cos(?*0.017453292519943295)*cos(%[1]s*0.017453292519943295)*sin((%[2]s*0.017453292519943295 - ?*0.017453292519943295)/2)*sin((%[2]s*0.017453292519943295 - ?*0.017453292519943295)/2) ) )
))`
	return fmt.Sprintf(tmpl, latCol, longCol)
}
