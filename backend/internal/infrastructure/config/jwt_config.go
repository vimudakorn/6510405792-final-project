package config

import (
	"fmt"
	"time"
)

type JWTConfig struct {
	AccessTokenSecret  string
	RefreshTokenSecret string
	AccessTokenExpiry  time.Duration
	RefreshTokenExpiry time.Duration
	Issuer             string
}

// LoadJWTConfig loads JWT configuaration from environment variables
func LoadJWTConfig() JWTConfig {
	return JWTConfig{
		AccessTokenSecret:  getEnv("JWT_ACCESS_SECRET", "access_secret_key"),
		RefreshTokenSecret: getEnv("JWT_REFRESH_SECRET", "refresh_secret_key"),
		AccessTokenExpiry:  getDurationEnv("JWT_ACCESS_EXPIRY", time.Minute*15),  // 15 minutes
		RefreshTokenExpiry: getDurationEnv("JWT_REFRESH_EXPIRY", time.Hour*24*7), // 7 days
		Issuer:             getEnv("JWT_ISSUER", "spr-auth-service"),
	}
}

// Validate validates JWT configuration
func (c *JWTConfig) Validate() error {
	if c.AccessTokenSecret == "access_secret_key" || c.RefreshTokenSecret == "refresh_secret_key" {
		// Log warning about using default secrets in production
	}

	if c.AccessTokenSecret == c.RefreshTokenSecret {
		return fmt.Errorf("JWT access and refresh secrets must be different")
	}

	return nil
}
