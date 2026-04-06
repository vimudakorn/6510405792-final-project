package middleware

import (
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

type PermissionMiddleware struct {
	jwtService service.JWTService
}

func NewPermissionMiddleware(jwtService service.JWTService) *PermissionMiddleware {
	return &PermissionMiddleware{
		jwtService: jwtService,
	}
}

// RequireRoles creates a middleware that requires the user to have at least one of the specified roles
func (m *PermissionMiddleware) RequireRoles(allowedRoles ...string) fiber.Handler {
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

		userInfo, err := m.jwtService.ValidateAccessToken(token)
		if err != nil {
			return response.Error(c, fiber.StatusUnauthorized, constants.MsgUnauthorized)
		}

		// Check if user has at least one of the required roles
		hasRole := false
		for _, userRole := range userInfo.Roles {
			for _, allowedRole := range allowedRoles {
				if userRole == allowedRole {
					hasRole = true
					break
				}
			}
			if hasRole {
				break
			}
		}

		if !hasRole {
			return response.Error(c, fiber.StatusForbidden, constants.MsgForbidden)
		}

		// Set profile ID in context
		c.Locals(constants.ProfileIDLocalKey, userInfo.ProfileID)
		c.Context().SetUserValue(constants.ProfileIDLocalKey, userInfo.ProfileID)

		// Set roles in context
		c.Locals(constants.RolesLocalKey, userInfo.Roles)
		c.Context().SetUserValue(constants.RolesLocalKey, userInfo.Roles)

		return c.Next()
	}
}
