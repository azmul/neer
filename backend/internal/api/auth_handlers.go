package api

import (
	"net/http"

	"github.com/gin-gonic/gin"

	"neer-backend/internal/auth"
	"neer-backend/internal/dto"
	"neer-backend/internal/service"
)

// RequestOTP godoc
// @Summary Request a one-time login code
// @Description Generates a 6-digit code. In dev mode it is returned in `devCode` and logged; in production it would be sent via SMS.
// @Tags auth
// @Accept json
// @Produce json
// @Param body body dto.OTPRequest true "Phone number"
// @Success 200 {object} dto.OTPResponse
// @Failure 400 {object} dto.ErrorResponse
// @Failure 429 {object} dto.ErrorResponse
// @Router /auth/request-otp [post]
func (h *Handler) RequestOTP(c *gin.Context) {
	var body dto.OTPRequest
	if err := c.ShouldBindJSON(&body); err != nil {
		h.fail(c, service.ErrValidation)
		return
	}
	code, err := h.svc.RequestOTP(c.Request.Context(), body.Phone)
	if err != nil {
		h.fail(c, err)
		return
	}
	resp := dto.OTPResponse{Message: "OTP sent"}
	if !h.cfg.IsProduction() {
		resp.DevCode = code // dev convenience only; never in production
	}
	c.JSON(http.StatusOK, resp)
}

// VerifyOTP godoc
// @Summary Verify a code and receive an access token
// @Tags auth
// @Accept json
// @Produce json
// @Param body body dto.VerifyRequest true "Phone + code"
// @Success 200 {object} dto.AuthResponse
// @Failure 400 {object} dto.ErrorResponse
// @Failure 401 {object} dto.ErrorResponse
// @Router /auth/verify-otp [post]
func (h *Handler) VerifyOTP(c *gin.Context) {
	var body dto.VerifyRequest
	if err := c.ShouldBindJSON(&body); err != nil {
		h.fail(c, service.ErrValidation)
		return
	}
	out, err := h.svc.VerifyOTP(c.Request.Context(), body.Phone, body.Code)
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Me godoc
// @Summary Current authenticated user
// @Tags auth
// @Produce json
// @Security BearerAuth
// @Success 200 {object} dto.AuthUser
// @Failure 401 {object} dto.ErrorResponse
// @Router /auth/me [get]
func (h *Handler) Me(c *gin.Context) {
	c.JSON(http.StatusOK, dto.AuthUser{
		ID:    c.GetString(auth.CtxUserID),
		Phone: c.GetString(auth.CtxPhone),
		Role:  c.GetString(auth.CtxRole),
	})
}
