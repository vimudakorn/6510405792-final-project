package middleware

import (
	"log/slog"
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

type AuthMiddleware struct {
	jwtService service.JWTService
}

func NewAuthMiddleware(jwtService service.JWTService) *AuthMiddleware {
	return &AuthMiddleware{
		jwtService: jwtService,
	}
}

func (m *AuthMiddleware) Authenticate() fiber.Handler {
	return func(c *fiber.Ctx) error {
		authHeader := c.Get("Authorization")
		if authHeader == "" {
			return response.Error(c, fiber.StatusUnauthorized, constants.MsgUnauthorized)
		}

		tokenParts := strings.Split(authHeader, " ")
		if len(tokenParts) != 2 || tokenParts[0] != "Bearer" {
			return response.Error(c, fiber.StatusUnauthorized, constants.MsgUnauthorized)
		}

		token := tokenParts[1]

		// Use usecase to get user info from token (shared logic with gRPC)
		userInfo, err := m.jwtService.ValidateAccessToken(token)
		if err != nil {
			slog.Warn("Authentication failed", "error", err)
			return response.Error(c, fiber.StatusUnauthorized, constants.MsgUnauthorized)
		}

		// Set user info in context
		c.Locals(constants.ProfileIDLocalKey, userInfo.ProfileID)
		c.Context().SetUserValue(constants.ProfileIDLocalKey, userInfo.ProfileID)

		// Set roles in context
		c.Locals(constants.RolesLocalKey, userInfo.Roles)
		c.Context().SetUserValue(constants.RolesLocalKey, userInfo.Roles)

		return c.Next()
	}
}
