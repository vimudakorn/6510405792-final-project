package handler

import (
	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	response "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/base/response"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

type RecommendationHandler struct {
	recommendationUsecase usecase.RecommendationUsecase
}

func NewRecommendationHandler(recommendationUsecase usecase.RecommendationUsecase) *RecommendationHandler {
	return &RecommendationHandler{recommendationUsecase: recommendationUsecase}
}

// TriggerTrain runs the recommendation dataset export and triggers model training (same as the daily cron).
// Admin only. Export builds parquet files from DB, uploads to MinIO and to the recommendation service.
func (h *RecommendationHandler) TriggerTrain(c *fiber.Ctx) error {
	if err := h.recommendationUsecase.UploadAndTrainNewModel(c.Context()); err != nil {
		return response.HandleError(c, err)
	}
	return response.Success(c, fiber.StatusOK, constants.OperationSuccess, fiber.Map{
		"message": "recommendation dataset export and train triggered successfully",
	})
}
