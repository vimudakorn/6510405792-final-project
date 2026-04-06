package service

import (
	"context"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
)

type GoogleService interface {
	GetGoogleAuthURL(state string) (string, error)
	GetGoogleUserInfo(code string) (*model.GoogleUserInfo, error)
	VerifyIDToken(ctx context.Context, idToken string) (*model.GoogleUserInfo, error)
}
