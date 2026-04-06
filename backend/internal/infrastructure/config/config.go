package config

import (
	"os"
	"strconv"
	"time"
)

type Config struct {
	Argon2                Argon2Config
	MinIO                 MinIOConfig
	Server                ServerConfig
	Database              DatabaseConfig
	JWTConfig             JWTConfig
	GoogleOAuth           GoogleOAuthConfig
	DefaultSystem         DefaultSystemConfig
	RecommendationService RecommendationServiceConfig
}

// LoadConfig loads configuaration from environment variables
func LoadConfig() (*Config, error) {
	config := &Config{
		Argon2:                LoadArgon2Config(),
		MinIO:                 LoadMinIOConfig(),
		Server:                LoadServerConfig(),
		Database:              LoadDatabaseConfig(),
		JWTConfig:             LoadJWTConfig(),
		GoogleOAuth:           LoadGoogleOAuthConfig(),
		DefaultSystem:         LoadDefaultSystemConfig(),
		RecommendationService: LoadRecommendationServiceConfig(),
	}

	return config, nil
}

// Validate validates the configuration
// func (c *Config) Validate() error {
// 	if err := c.JWT.Validate(); err != nil {
// 		return err
// 	}

// 	return nil
// }

// IsProduction returns true if running in production environment
func (c *Config) IsProduction() bool {
	return IsProduction()
}

// IsDevelopment returns true if running in development environment
func (c *Config) IsDevelopment() bool {
	return IsDevelopment()
}

// getEnv gets an environment variable with a default value
func getEnv(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
}

// getIntEnv gets an integer environment variable with a default value
func getIntEnv(key string, defaultValue int) int {
	if value := os.Getenv(key); value != "" {
		if intValue, err := strconv.Atoi(value); err == nil {
			return intValue
		}
	}
	return defaultValue
}

// getFloatEnv gets a float64 environment variable with a default value
func getFloatEnv(key string, defaultValue float64) float64 {
	if value := os.Getenv(key); value != "" {
		if floatValue, err := strconv.ParseFloat(value, 64); err == nil {
			return floatValue
		}
	}
	return defaultValue
}

// getDurationEnv gets a duration environment variable with a default value
func getDurationEnv(key string, defaultValue time.Duration) time.Duration {
	if value := os.Getenv(key); value != "" {
		if duration, err := time.ParseDuration(value); err == nil {
			return duration
		}
	}
	return defaultValue
}

// IsProduction returns true if running in production environment
func IsProduction() bool {
	return getEnv("ENV", "development") == "production"
}

// IsDevelopment returns true if running in development environment
func IsDevelopment() bool {
	return getEnv("ENV", "development") == "development"
}
