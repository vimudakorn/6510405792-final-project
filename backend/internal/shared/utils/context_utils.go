package utils

import (
	"context"

	"github.com/gofiber/fiber/v2"
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
)

// GetProfileIDFromContext extracts and parses profile ID from fiber context locals
// Returns the parsed UUID or an AppError if the profile ID is not found or invalid
func GetProfileIDFromFiberContext(c *fiber.Ctx) (uuid.UUID, error) {
	localProfileId, ok := c.Locals(constants.ProfileIDLocalKey).(string)
	if !ok {
		return uuid.Nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	profileId, err := uuid.Parse(localProfileId)
	if err != nil {
		return uuid.Nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	return profileId, nil
}

// GetProfileIDFromContext extracts and parses profile ID from context.Context
// Returns the parsed UUID or an AppError if the profile ID is not found or invalid
func GetProfileIDFromContext(ctx context.Context) (uuid.UUID, error) {
	userValue := ctx.Value(constants.ProfileIDLocalKey)
	if userValue == nil {
		return uuid.Nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
	}

	var profileID uuid.UUID
	var ok bool

	// Try to get as uuid.UUID first
	if profileID, ok = userValue.(uuid.UUID); ok {
		return profileID, nil
	}

	// Try to get as string and parse
	if profileIDStr, ok := userValue.(string); ok {
		parsedID, err := uuid.Parse(profileIDStr)
		if err != nil {
			return uuid.Nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
		}
		return parsedID, nil
	}

	return uuid.Nil, exceptions.NewUnauthorizedError(constants.MsgUnauthorized)
}

// GetRolesFromFiberContext extracts roles from fiber context locals
// Returns the roles slice or an empty slice if roles are not found
func GetRolesFromFiberContext(c *fiber.Ctx) []string {
	localRoles, ok := c.Locals(constants.RolesLocalKey).([]string)
	if !ok {
		return []string{}
	}
	return localRoles
}

// GetRolesFromContext extracts roles from context.Context
// Returns the roles slice or an empty slice if roles are not found
func GetRolesFromContext(ctx context.Context) []string {
	userValue := ctx.Value(constants.RolesLocalKey)
	if userValue == nil {
		return []string{}
	}

	// Try to get as []string first
	if roles, ok := userValue.([]string); ok {
		return roles
	}

	// Try to get as []interface{} and convert
	if rolesInterface, ok := userValue.([]interface{}); ok {
		var roles []string
		for _, roleInterface := range rolesInterface {
			if role, ok := roleInterface.(string); ok {
				roles = append(roles, role)
			}
		}
		return roles
	}

	return []string{}
}
