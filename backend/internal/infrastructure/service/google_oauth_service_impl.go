package service

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net/http"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/config"

	"golang.org/x/oauth2"
	"golang.org/x/oauth2/google"
	"google.golang.org/api/idtoken"
)

type googleServiceImpl struct {
	config *oauth2.Config
}

func NewGoogleOAuthServiceImpl(cfg *config.GoogleOAuthConfig) service.GoogleService {
	return &googleServiceImpl{
		config: &oauth2.Config{
			ClientID:     cfg.ClientID,
			ClientSecret: cfg.ClientSecret,
			RedirectURL:  cfg.RedirectURL,
			Scopes:       []string{"openid", "email", "profile"},
			Endpoint:     google.Endpoint,
		},
	}
}

func (s *googleServiceImpl) GetGoogleAuthURL(state string) (string, error) {
	return s.config.AuthCodeURL(state), nil
}

func (s *googleServiceImpl) GetGoogleUserInfo(code string) (*model.GoogleUserInfo, error) {
	// 1. Exchange authorization code for token
	ctx := context.Background()
	token, err := s.config.Exchange(ctx, code)
	if err != nil {
		return nil, fmt.Errorf("failed to exchange code for token: %w", err)
	}

	// 2. Use token to get user info
	client := s.config.Client(ctx, token)
	resp, err := client.Get("https://www.googleapis.com/oauth2/v3/userinfo")
	if err != nil {
		return nil, fmt.Errorf("failed to get user info: %w", err)
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("google API returned status %d", resp.StatusCode)
	}

	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return nil, fmt.Errorf("failed to read response body: %w", err)
	}

	log.Println("body", string(body))

	var userInfo model.GoogleUserInfo
	if err := json.Unmarshal(body, &userInfo); err != nil {
		return nil, fmt.Errorf("failed to unmarshal user info: %w", err)
	}

	return &userInfo, nil
}

func (s *googleServiceImpl) VerifyIDToken(ctx context.Context, idToken string) (*model.GoogleUserInfo, error) {
	// Validate the ID token
	payload, err := idtoken.Validate(ctx, idToken, s.config.ClientID)
	if err != nil {
		return nil, fmt.Errorf("failed to verify token: %w", err)
	}

	// Add "sub" (subject) to claims if not present
	claims := make(map[string]interface{})
	for k, v := range payload.Claims {
		claims[k] = v
	}
	claims["sub"] = payload.Subject

	// Marshal claims to JSON
	claimsJSON, err := json.Marshal(claims)
	if err != nil {
		return nil, fmt.Errorf("failed to marshal claims: %w", err)
	}

	// Unmarshal JSON to GoogleUserInfo (same as GetGoogleUserInfo)
	var userInfo model.GoogleUserInfo
	if err := json.Unmarshal(claimsJSON, &userInfo); err != nil {
		return nil, fmt.Errorf("failed to unmarshal user info: %w", err)
	}

	return &userInfo, nil
}
