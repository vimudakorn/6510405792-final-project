package config

import "time"

// RecommendationServiceConfig configures the recommendation service client (base URL, auth).
type RecommendationServiceConfig struct {
	// URL is the service base URL without path (e.g. http://rec:8000 or http://host.docker.internal:8000).
	// Paths for specific endpoints are appended in the client.
	URL string

	// AuthHeader is the header name for auth (e.g. Authorization, X-API-Key). Empty disables.
	AuthHeader string
	// AuthValue is the header value for auth (e.g. "Bearer <token>" or "<api-key>").
	AuthValue string

	// FormField is multipart form field name for the file (default: "file").
	FormField string

	// Timeout for the HTTP request (upload+batch train can take several minutes).
	Timeout time.Duration
}

func LoadRecommendationServiceConfig() RecommendationServiceConfig {
	return RecommendationServiceConfig{
		URL:        getEnv("RECOMMENDATION_SERVICE_URL", "http://localhost:8000"),
		AuthHeader: getEnv("RECOMMENDATION_SERVICE_AUTH_HEADER", "Authorization"),
		AuthValue:  getEnv("RECOMMENDATION_SERVICE_AUTH_VALUE", ""),
		FormField:  getEnv("RECOMMENDATION_SERVICE_FORM_FIELD", "file"),
		Timeout:    getDurationEnv("RECOMMENDATION_SERVICE_TIMEOUT", 10*time.Minute),
	}
}
