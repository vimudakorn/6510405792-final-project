package config

import "errors"

type GoogleOAuthConfig struct {
	ClientID            string // Google OAuth Client ID
	ClientSecret        string // Google OAuth Client Secret
	RedirectURL         string // Backend callback URL (e.g., http://localhost:8080/api/v1/auth/google/callback)
	FrontendCallbackURL string // Frontend callback URL where to redirect after login (e.g., http://localhost:3000/auth/callback)
}

func LoadGoogleOAuthConfig() GoogleOAuthConfig {
	return GoogleOAuthConfig{
		ClientID:            getEnv("GOOGLE_CLIENT_ID", ""),
		ClientSecret:        getEnv("GOOGLE_CLIENT_SECRET", ""),
		RedirectURL:         getEnv("GOOGLE_REDIRECT_URL", ""),
		FrontendCallbackURL: getEnv("GOOGLE_FRONTEND_CALLBACK_URL", ""),
	}
}

func (c *GoogleOAuthConfig) Validate() error {
	if c.ClientID == "" {
		return errors.New("GOOGLE_CLIENT_ID is required")
	}
	if c.ClientSecret == "" {
		return errors.New("GOOGLE_CLIENT_SECRET is required")
	}
	if c.RedirectURL == "" {
		return errors.New("GOOGLE_REDIRECT_URL is required")
	}
	return nil
}
