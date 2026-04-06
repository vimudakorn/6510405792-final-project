package handler

import (
	"context"
	"encoding/json"
	"log/slog"

	"github.com/doquangtan/socketio/v4"
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/usecase"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/exceptions"
)

// RiderReadyHandler handles rider_ready and rider_not_ready WebSocket events.
type RiderReadyHandler struct {
	wsService         service.WebSocketService
	connectionHandler *ConnectionHandler
	orderUsecase      usecase.OrderUsecase
	riderUsecase      usecase.RiderUsecase
}

// NewRiderReadyHandler creates a new rider ready handler.
func NewRiderReadyHandler(wsService service.WebSocketService, connectionHandler *ConnectionHandler, orderUsecase usecase.OrderUsecase, riderUsecase usecase.RiderUsecase) *RiderReadyHandler {
	return &RiderReadyHandler{
		wsService:         wsService,
		connectionHandler: connectionHandler,
		orderUsecase:      orderUsecase,
		riderUsecase:      riderUsecase,
	}
}

// RiderReadyRequest is the payload for rider_ready event (latitude/longitude optional).
type RiderReadyRequest struct {
	Latitude  float64 `json:"latitude"`
	Longitude float64 `json:"longitude"`
}

// HandleRiderReady handles rider_ready: mark this rider as ready to accept work, with optional location.
func (h *RiderReadyHandler) HandleRiderReady(socket *socketio.Socket, event *socketio.EventPayload) {
	emitRiderReadyError := func(msg string) {
		socket.Emit(constants.EventRiderReadyError, map[string]interface{}{"message": msg})
	}
	socketID := socket.Id
	profileIDStr, ok := h.connectionHandler.GetProfileID(socketID)
	if !ok {
		emitRiderReadyError("Not authenticated")
		return
	}
	profileID, err := uuid.Parse(profileIDStr)
	if err != nil {
		emitRiderReadyError("Invalid profile ID")
		return
	}
	if h.wsService == nil {
		emitRiderReadyError("Service unavailable")
		return
	}
	ctxValidate := context.Background()
	if err := h.riderUsecase.ValidateCanSetRiderReady(ctxValidate, profileID); err != nil {
		if appErr, ok := err.(*exceptions.AppError); ok {
			emitRiderReadyError(appErr.Message)
		} else {
			emitRiderReadyError("Service unavailable")
		}
		return
	}

	// Block rider_ready if this rider already has an active delivery order assigned to them.
	if h.orderUsecase != nil {
		ctx := context.WithValue(context.Background(), constants.ProfileIDLocalKey, profileIDStr)
		activeOrders, err := h.orderUsecase.GetActiveOrders(ctx)
		if err == nil {
			for _, o := range activeOrders {
				if o.RiderInfo != nil && o.RiderInfo.RiderProfileID == profileID {
					emitRiderReadyError("You already have an active order and cannot be ready for new jobs")
					return
				}
			}
		}
	}

	var lat, long float64
	if len(event.Data) > 0 {
		if dataBytes, err := json.Marshal(event.Data[0]); err == nil {
			var req RiderReadyRequest
			_ = json.Unmarshal(dataBytes, &req)
			lat, long = req.Latitude, req.Longitude
		}
	}
	h.wsService.SetRiderReady(profileID, lat, long)
	slog.Debug("Rider set ready", "profile_id", profileID)
	if h.orderUsecase != nil {
		ctx := context.Background()
		h.orderUsecase.TryOfferFindingOrders(ctx)
	}
}

// HandleRiderNotReady handles rider_not_ready: remove this rider from the ready set.
// If they had pending job offers, order usecase will deduct behavior score and re-offer those orders to others.
func (h *RiderReadyHandler) HandleRiderNotReady(socket *socketio.Socket, event *socketio.EventPayload) {
	socketID := socket.Id
	profileIDStr, ok := h.connectionHandler.GetProfileID(socketID)
	if !ok {
		socket.Emit(constants.EventError, map[string]interface{}{"message": "Not authenticated"})
		return
	}
	profileID, err := uuid.Parse(profileIDStr)
	if err != nil {
		socket.Emit(constants.EventError, map[string]interface{}{"message": "Invalid profile ID"})
		return
	}
	if h.wsService != nil {
		h.wsService.SetRiderNotReady(profileID)
	}
	if h.orderUsecase != nil {
		ctx := context.Background()
		h.orderUsecase.OnRiderNotReady(ctx, profileID)
	}
	slog.Debug("Rider set not ready", "profile_id", profileID)
}
