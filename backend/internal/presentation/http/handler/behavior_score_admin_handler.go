package handler

import (
	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/utils"
)

type BehaviorScoreAdminHandler struct {
	behaviorScoreUsecase usecase.BehaviorScoreUsecase
}

func NewBehaviorScoreAdminHandler(behaviorScoreUsecase usecase.BehaviorScoreUsecase) *BehaviorScoreAdminHandler {
	return &BehaviorScoreAdminHandler{behaviorScoreUsecase: behaviorScoreUsecase}
}

// FindBehaviorScoreDeductionLogsPagination returns paginated behavior score deduction events (score_delta < 0). Admin only.
func (h *BehaviorScoreAdminHandler) FindBehaviorScoreDeductionLogsPagination(c *fiber.Ctx) error {
	req := &model.FindBehaviorScoreDeductionLogsPaginationRequest{}
	utils.InitUniversalOffsetPaginationFromQuery(c, &req.UniversalPaginationRequest)
	res, err := h.behaviorScoreUsecase.FindBehaviorScoreDeductionLogsPagination(c.Context(), req)
	if err != nil {
		return response.HandleError(c, err)
	}
	return response.SuccessWithPagination(c, fiber.StatusOK, constants.OperationSuccess, res.Events, res.Pagination)
}
