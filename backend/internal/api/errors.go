package api

import (
	"errors"
	"net/http"

	"github.com/gin-gonic/gin"

	"neer-backend/internal/auth"
	"neer-backend/internal/dto"
	"neer-backend/internal/service"
)

const ctxRequestID = "requestID"

// requestID assigns a random id to each request (for correlating client-facing
// error responses with server logs).
func requestID() gin.HandlerFunc {
	return func(c *gin.Context) {
		id := auth.NewID()[:12]
		c.Set(ctxRequestID, id)
		c.Header("X-Request-ID", id)
		c.Next()
	}
}

// fail maps a (service) error to an HTTP status + a generic client message,
// logging the real error server-side without leaking internals.
func (h *Handler) fail(c *gin.Context, err error) {
	rid := c.GetString(ctxRequestID)
	status, msg := http.StatusInternalServerError, "something went wrong"

	switch {
	case errors.Is(err, service.ErrValidation):
		status, msg = http.StatusBadRequest, "invalid request"
	case errors.Is(err, service.ErrInvalidCode):
		status, msg = http.StatusUnauthorized, "invalid or expired code"
	case errors.Is(err, service.ErrRateLimited):
		status, msg = http.StatusTooManyRequests, "too many requests, try again later"
	case errors.Is(err, service.ErrNotFound):
		status, msg = http.StatusNotFound, "not found"
	case errors.Is(err, service.ErrUnauthorized):
		status, msg = http.StatusUnauthorized, "unauthorized"
	}

	if status >= 500 {
		h.log.Error("request failed", "requestId", rid, "path", c.FullPath(), "err", err)
	}
	c.JSON(status, dto.ErrorResponse{Error: msg, RequestID: rid})
}
