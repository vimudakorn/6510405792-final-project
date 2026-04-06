package handler

import (
	"log"
	"strconv"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

type CartHandler struct {
	cartUsecase usecase.CartUsecase
}

func NewCartHandler(cartUsecase usecase.CartUsecase) *CartHandler {
	return &CartHandler{cartUsecase: cartUsecase}
}

// Q: can we create cart when create account or when should we create it?
func (ch *CartHandler) AddItemToCart(c *fiber.Ctx) error {
	req := &model.CartItemCreateRequest{}

	if err := middleware.ValidateAndBind(c, req); err != nil {
		log.Println("Error validating request:", err)
		return response.HandleError(c, err)
	}

	if err := ch.cartUsecase.AddCartItem(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}
	return response.SuccessWithoutMessage(c, fiber.StatusCreated, constants.MsgCartItemAddedSuccess)
}

func (ch *CartHandler) ListInCart(c *fiber.Ctx) error {
	cartResponse, err := ch.cartUsecase.FindCartsByProfileID(c.Context())
	if err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusOK, constants.MsgSuccess, cartResponse)
}

func (ch *CartHandler) UpdateCart(c *fiber.Ctx) error {
	cartIDStr := c.Params("cart_id")
	cartID, err := strconv.ParseInt(cartIDStr, 10, 64)
	if err != nil {
		return response.HandleError(c, err)
	}

	req := &model.CartUpdateRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		log.Println("Error validating request:", err)
		return response.HandleError(c, err)
	}

	if err := ch.cartUsecase.UpdateCart(c.Context(), cartID, req); err != nil {
		return response.HandleError(c, err)
	}

	return response.SuccessWithoutMessage(c, fiber.StatusOK, constants.MsgCartUpdateSuccess)
}

func (ch *CartHandler) DeleteCart(c *fiber.Ctx) error {
	cartIDStr := c.Params("cart_id")
	cartID, err := strconv.ParseInt(cartIDStr, 10, 64)
	if err != nil {
		return response.HandleError(c, err)
	}

	if err := ch.cartUsecase.DeleteCart(c.Context(), cartID); err != nil {
		return response.HandleError(c, err)
	}

	return response.SuccessWithoutMessage(c, fiber.StatusOK, constants.MsgCartDeleteSuccess)
}

func (ch *CartHandler) GetCartByID(c *fiber.Ctx) error {
	cartIDStr := c.Params("cart_id")
	cartID, err := strconv.ParseInt(cartIDStr, 10, 64)
	if err != nil {
		return response.HandleError(c, err)
	}

	cartResponse, err := ch.cartUsecase.FindCartByID(c.Context(), cartID)
	if err != nil {
		return response.HandleError(c, err)
	}

	return response.Success(c, fiber.StatusOK, constants.MsgSuccess, cartResponse)
}

func (ch *CartHandler) UpdateCartItem(c *fiber.Ctx) error {
	cartItemIDStr := c.Params("cart_item_id")
	cartItemID, err := strconv.ParseInt(cartItemIDStr, 10, 64)
	if err != nil {
		return response.HandleError(c, err)
	}

	req := &model.CartItemUpdateRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		log.Println("Error validating request:", err)
		return response.HandleError(c, err)
	}

	if err := ch.cartUsecase.UpdateCartItem(c.Context(), cartItemID, req); err != nil {
		return response.HandleError(c, err)
	}

	return response.SuccessWithoutMessage(c, fiber.StatusOK, constants.MsgCartItemUpdatedSuccess)
}

func (ch *CartHandler) DeleteCartItem(c *fiber.Ctx) error {
	cartItemIDStr := c.Params("cart_item_id")
	cartItemID, err := strconv.ParseInt(cartItemIDStr, 10, 64)
	if err != nil {
		return response.HandleError(c, err)
	}

	if err := ch.cartUsecase.DeleteCartItem(c.Context(), cartItemID); err != nil {
		return response.HandleError(c, err)
	}

	return response.SuccessWithoutMessage(c, fiber.StatusOK, constants.MsgCartItemDeletedSuccess)
}
