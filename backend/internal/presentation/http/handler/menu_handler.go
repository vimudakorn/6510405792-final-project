package handler

import (
	"strconv"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type MenuHandler struct {
	menuUsecase usecase.MenuUsecase
}

func NewMenuHandler(menuUsecase usecase.MenuUsecase) *MenuHandler {
	return &MenuHandler{menuUsecase: menuUsecase}
}

func (m *MenuHandler) CreateMenu(c *fiber.Ctx) error {
	req := &model.MenuCreateRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	created, err := m.menuUsecase.CreateMenu(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusCreated, constants.MsgMenuCreatedSuccess, created)
}

func (m *MenuHandler) UpdateMenu(c *fiber.Ctx) error {
	menuIDStr := c.Params("menu_id")
	menuID, err := strconv.ParseInt(menuIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	// Q: in this case i need to change request right because attr, attrValue need ID of them
	req := &model.MenuUpdateRequest{
		MenuID: menuID,
	}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := m.menuUsecase.UpdateOwnMenuByMenuID(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}

	return response.SuccessWithoutMessage(c, fiber.StatusOK, constants.MsgMenuUpdatedSuccess)
}

func (m *MenuHandler) DeleteMenu(c *fiber.Ctx) error {
	menuIDStr := c.Params("menu_id")
	menuID, err := strconv.ParseInt(menuIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	if err := m.menuUsecase.DeleteOwnMenuByMenuID(c.Context(), menuID); err != nil {
		return response.HandleError(c, err)
	}

	return response.SuccessWithoutMessage(c, fiber.StatusOK, constants.MsgMenuDeletedSuccess)
}

func (m *MenuHandler) UpdateMenuImage(c *fiber.Ctx) error {
	// // Q: this one also change to param instead of get from request right?
	// menuIDStr := c.FormValue("menu_id")
	menuIDStr := c.Params("menu_id")
	menuID, err := strconv.ParseInt(menuIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}
	formFileData, err := utils.ParseFormFile(c, "file")
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, err.Error())
	}

	// Q: but this one use like this is correct right?
	updateReq := &model.MenuImageUpdateRequest{
		MenuID:    menuID,
		MenuImage: formFileData,
	}

	if err := middleware.ValidateAndBind(c, updateReq); err != nil {
		return response.HandleError(c, err)
	}

	if err := m.menuUsecase.UpdateMenuImage(c.Context(), updateReq); err != nil {
		return response.HandleError(c, err)
	}
	return response.SuccessWithoutMessage(c, fiber.StatusOK, constants.MsgMenuUpdatedSuccess)
}

func (m *MenuHandler) GetAllMenuInStore(c *fiber.Ctx) error {
	storeIDStr := c.Params("store_id")
	storeID, err := strconv.ParseInt(storeIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	menus, err := m.menuUsecase.FindAllByStoreID(c.Context(), storeID)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgSuccess, menus)
}

func (m *MenuHandler) GetOwnMenus(c *fiber.Ctx) error {
	menus, err := m.menuUsecase.FindOwnMenus(c.Context())
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgSuccess, menus)
}

// GetMenuDetail returns a single menu by menu_id (uses FindByMenuID usecase).
func (m *MenuHandler) GetMenuDetail(c *fiber.Ctx) error {
	menuIDStr := c.Params("menu_id")
	menuID, err := strconv.ParseInt(menuIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidInput)
	}

	menu, err := m.menuUsecase.FindByMenuID(c.Context(), menuID)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgSuccess, menu)
}

// GetRecommendations returns personalized menu recommendations. Lat/long required; profile from context; K and radius from config/usecase.
func (m *MenuHandler) GetRecommendations(c *fiber.Ctx) error {
	req := &model.MenuRecommendationRequest{}
	if err := middleware.ValidateAndBindQuery(c, req); err != nil {
		return response.HandleError(c, err)
	}
	recommendations, err := m.menuUsecase.GetRecommendations(c.Context(), &req.Latitude, &req.Longitude)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, fiber.Map{
		"recommendations": recommendations,
	})
}
