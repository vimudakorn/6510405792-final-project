package handler

import (
	"github.com/gofiber/fiber/v2"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
)

type HealthHandler struct{}

func NewHealthHandler() *HealthHandler {
	return &HealthHandler{}
}

func (h *HealthHandler) HealthCheck(c *fiber.Ctx) error {
	return response.SuccessWithoutMessage(c, fiber.StatusOK, nil)
}

func (h *HealthHandler) Ready(c *fiber.Ctx) error {
	data := fiber.Map{
		"status":  "ready",
		"service": "auth-service",
	}

	return response.SuccessWithoutMessage(c, fiber.StatusOK, data)
}

func (h *HealthHandler) Live(c *fiber.Ctx) error {
	data := fiber.Map{
		"status": "alive",
	}

	return response.SuccessWithoutMessage(c, fiber.StatusOK, data)
}
