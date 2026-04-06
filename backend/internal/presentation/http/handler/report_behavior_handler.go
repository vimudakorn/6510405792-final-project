package handler

import (
	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/presentation/http/middleware"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type ReportBehaviorHandler struct {
	reportBehaviorUsecase usecase.ReportBehaviorUsecase
}

func NewReportBehaviorHandler(reportBehaviorUsecase usecase.ReportBehaviorUsecase) *ReportBehaviorHandler {
	return &ReportBehaviorHandler{reportBehaviorUsecase: reportBehaviorUsecase}
}

func (r *ReportBehaviorHandler) CreateReport(c *fiber.Ctx) error {
	req := &model.ReportBehaviorCreateRequest{}
	if err := middleware.ValidateAndBind(c, req); err != nil {
		return response.HandleError(c, err)
	}

	if err := r.reportBehaviorUsecase.CreateReport(c.Context(), req); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusCreated, constants.MsgReportBehaviorCreatedSuccess, nil)
}

func (r *ReportBehaviorHandler) FindReportBehaviorPagination(c *fiber.Ctx) error {
	req := &model.FindReportBehaviorPaginationRequest{}
	utils.InitUniversalOffsetPaginationFromQuery(c, &req.UniversalPaginationRequest)

	// Call usecase
	paginationResponse, err := r.reportBehaviorUsecase.FindReportBehaviorPagination(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}

	// Return response with header, data, pagination structure
	return response.SuccessWithPagination(c, fiber.StatusOK, constants.OperationSuccess, paginationResponse.ReportBehaviors, paginationResponse.Pagination)
}
