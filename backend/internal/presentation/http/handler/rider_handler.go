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

type RiderHandler struct {
	riderUsecase usecase.RiderUsecase
}

func NewRiderHandler(riderUsecase usecase.RiderUsecase) *RiderHandler {
	return &RiderHandler{riderUsecase: riderUsecase}
}

func (r *RiderHandler) CreateRider(c *fiber.Ctx) error {
	firstName := c.FormValue("first_name")
	lastName := c.FormValue("last_name")
	studentID := c.FormValue("student_id")
	faculty := c.FormValue("faculty")
	department := c.FormValue("department")

	// Parse document files by field name (extensible for future document types)
	studentCardFront, err := utils.ParseFormFile(c, "student_card_front")
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, err.Error())
	}
	studentCardBack, err := utils.ParseFormFile(c, "student_card_back")
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, err.Error())
	}
	nationalIDFront, err := utils.ParseFormFileOptional(c, "national_id_front")
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, err.Error())
	}
	nationalIDBack, err := utils.ParseFormFileOptional(c, "national_id_back")
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, err.Error())
	}

	req := &model.CreateRiderRequest{
		FirstName:        firstName,
		LastName:         lastName,
		StudentID:        studentID,
		Faculty:          faculty,
		Department:       department,
		StudentCardFront: studentCardFront,
		StudentCardBack:  studentCardBack,
		NationalIDFront:  nationalIDFront,
		NationalIDBack:   nationalIDBack,
	}

	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := r.riderUsecase.Create(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusCreated, constants.MsgRiderCreatedSuccess, nil)
}

func (r *RiderHandler) GetRiderInfo(c *fiber.Ctx) error {
	info, err := r.riderUsecase.GetRiderInfo(c.Context())
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, info)
}

func (r *RiderHandler) UpdateOwnRiderProfileImage(c *fiber.Ctx) error {
	formFileData, err := utils.ParseFormFile(c, "file")
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, err.Error())
	}

	req := &model.UpdateRiderProfileImageRequest{
		ProfileImage: formFileData,
	}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := r.riderUsecase.UpdateRiderProfileImage(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgUpdated, nil)
}

func (r *RiderHandler) DeleteOwnRiderProfileImage(c *fiber.Ctx) error {
	if err := r.riderUsecase.DeleteRiderProfileImage(c.Context()); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgUpdated, nil)
}

func (r *RiderHandler) AdminUpdateVerifyStatus(c *fiber.Ctx) error {
	riderIDStr := c.Params("rider_id")
	riderID, err := strconv.ParseInt(riderIDStr, 10, 64)
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidRiderID)
	}

	isVerify, err := strconv.ParseBool(c.Query("is_verify"))
	if err != nil {
		return response.Error(c, fiber.StatusBadRequest, constants.MsgInvalidIsVerifyValue)
	}

	if err := r.riderUsecase.AdminUpdateVerifyStatus(c.Context(), riderID, isVerify); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.MsgRiderVerifiedSuccess, nil)
}
