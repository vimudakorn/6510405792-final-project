package handler

import (
	"path/filepath"
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

// contentTypes maps file extension to Content-Type for media responses.
var contentTypes = map[string]string{
	".jpg":  "image/jpeg",
	".jpeg": "image/jpeg",
	".png":  "image/png",
	".gif":  "image/gif",
	".webp": "image/webp",
	".pdf":  "application/pdf",
}

const defaultContentType = "application/octet-stream"

// contentTypeFromKey returns Content-Type for a MinIO object key (by file extension).
func contentTypeFromKey(key string) string {
	ext := strings.ToLower(filepath.Ext(key))
	if ct, ok := contentTypes[ext]; ok {
		return ct
	}
	return defaultContentType
}

// publicPrefixes are MinIO key prefixes allowed for public media (no auth).
var publicPrefixes = []string{
	constants.ProfileImagePath + "/",
	constants.RiderProfileImagePath + "/",
	constants.AdminProfileImagePath + "/",
	constants.StoreImagePath + "/",
	constants.MenuImagePath + "/",
}

// adminPrefixes are MinIO key prefixes allowed only for admin (Bearer token + admin role required).
var adminPrefixes = []string{
	constants.RiderDocumentsPath + "/",
	constants.StudentCardImagePath + "/",
}

func keyHasPrefix(key string, prefixes []string) bool {
	for _, p := range prefixes {
		if strings.HasPrefix(key, p) {
			return true
		}
	}
	return false
}

type MediaHandler struct {
	minioClient service.MinIOClientService
	jwtService  service.JWTService
}

func NewMediaHandler(minioClient service.MinIOClientService, jwtService service.JWTService) *MediaHandler {
	return &MediaHandler{minioClient: minioClient, jwtService: jwtService}
}

// Serve handles GET /api/v1/media/* in a single endpoint:
// - Keys under profile-images, store-images, menu-images: served without auth.
// - Keys under rider-documents, student-card-images: require Authorization Bearer token with admin role.
func (h *MediaHandler) Serve(c *fiber.Ctx) error {
	key := c.Params("*")
	if key == "" {
		return response.Error(c, fiber.StatusNotFound, constants.MsgNotFound)
	}

	if keyHasPrefix(key, adminPrefixes) {
		authHeader := c.Get("Authorization")
		if authHeader == "" {
			return response.Error(c, fiber.StatusUnauthorized, constants.MsgUnauthorized)
		}
		parts := strings.SplitN(authHeader, " ", 2)
		if len(parts) != 2 || parts[0] != "Bearer" {
			return response.Error(c, fiber.StatusUnauthorized, constants.MsgUnauthorized)
		}
		userInfo, err := h.jwtService.ValidateAccessToken(parts[1])
		if err != nil {
			return response.Error(c, fiber.StatusUnauthorized, constants.MsgUnauthorized)
		}
		hasAdmin := false
		for _, r := range userInfo.Roles {
			if r == constants.RoleAdmin {
				hasAdmin = true
				break
			}
		}
		if !hasAdmin {
			return response.Error(c, fiber.StatusForbidden, constants.MsgForbidden)
		}
	}

	if !keyHasPrefix(key, publicPrefixes) && !keyHasPrefix(key, adminPrefixes) {
		return response.Error(c, fiber.StatusNotFound, constants.MsgNotFound)
	}

	data, err := h.minioClient.GetFile(c.Context(), key)
	if err != nil {
		return response.Error(c, fiber.StatusNotFound, constants.MsgNotFound)
	}
	c.Set(fiber.HeaderContentType, contentTypeFromKey(key))
	return c.Send(data)
}
