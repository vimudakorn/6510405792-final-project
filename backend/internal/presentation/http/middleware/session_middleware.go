package middleware

import (
	"log/slog"
	"strings"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"

	"github.com/gofiber/fiber/v2"
)

type SessionMiddleware struct {
	authUseCase usecase.AuthUsecase
}

func NewSessionMiddleware(authUseCase usecase.AuthUsecase) *SessionMiddleware {
	return &SessionMiddleware{
		authUseCase: authUseCase,
	}
}

func (m *SessionMiddleware) ValidateSession() fiber.Handler {
	return func(c *fiber.Ctx) error {
		beanUtils := utils.NewBeanUtils()
		refreshToken := ""

		// Try to get refresh token from cookie first
		if !beanUtils.IsEmpty(c.Cookies("refresh_token")) {
			refreshToken = c.Cookies("refresh_token")
		}

		// If not in cookie, try Authorization header
		if beanUtils.IsEmpty(refreshToken) && !beanUtils.IsEmpty(c.Get("Authorization")) {
			authHeader := c.Get("Authorization")
			tokenParts := strings.Split(authHeader, " ")
			if len(tokenParts) == 2 && tokenParts[0] == "Bearer" {
				refreshToken = tokenParts[1]
			}
		}

		// Check if refresh token is present
		if beanUtils.IsEmpty(refreshToken) {
			return response.Error(c, fiber.StatusUnauthorized, constants.MsgMissingToken)
		}

		// Use usecase to validate session (shared logic with gRPC)
		refreshClaims, err := m.authUseCase.ValidateRefreshToken(c.Context(), refreshToken)
		if err != nil {
			slog.Warn("Session validation failed", "error", err)
			return response.Error(c, fiber.StatusUnauthorized, constants.MsgUnauthorized)
		}

		// Set ProfileID in context (Optional)
		// c.Locals(constants.ProfileIDLocalKey, refreshClaims.ProfileID)

		// Set ProfileID in context for audit fields
		c.Context().SetUserValue(constants.ProfileIDLocalKey, refreshClaims.ProfileID)

		return c.Next()
	}
}
