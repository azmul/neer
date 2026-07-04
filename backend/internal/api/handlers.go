// Package api is the HTTP transport layer: Gin handlers, routing, and error
// mapping. Handlers are thin — they delegate to the service layer.
package api

import (
	"log/slog"
	"net/http"

	"github.com/gin-gonic/gin"

	"neer-backend/internal/auth"
	"neer-backend/internal/config"
	"neer-backend/internal/dto"
	"neer-backend/internal/service"
)

// Handler wires the service + auth into HTTP endpoints.
type Handler struct {
	svc  *service.Service
	auth *auth.Service
	cfg  config.Config
	log  *slog.Logger
}

// New builds an api.Handler.
func New(svc *service.Service, authSvc *auth.Service, cfg config.Config, log *slog.Logger) *Handler {
	return &Handler{svc: svc, auth: authSvc, cfg: cfg, log: log}
}

// Health godoc
// @Summary  Liveness probe
// @Tags     system
// @Produce  json
// @Success  200 {object} dto.HealthResponse
// @Router   /health [get]
func (h *Handler) Health(c *gin.Context) {
	c.JSON(http.StatusOK, dto.HealthResponse{Status: "ok"})
}

// Doctors godoc
// @Summary List specialists
// @Tags booking
// @Produce json
// @Security BearerAuth
// @Success 200 {array} dto.Doctor
// @Failure 500 {object} dto.ErrorResponse
// @Router /doctors [get]
func (h *Handler) Doctors(c *gin.Context) {
	out, err := h.svc.Doctors(c.Request.Context())
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Slots godoc
// @Summary List consultation time slots
// @Tags booking
// @Produce json
// @Security BearerAuth
// @Success 200 {array} dto.TimeSlot
// @Failure 500 {object} dto.ErrorResponse
// @Router /slots [get]
func (h *Handler) Slots(c *gin.Context) {
	out, err := h.svc.Slots(c.Request.Context())
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Packages godoc
// @Summary List subscription packages
// @Tags catalog
// @Produce json
// @Security BearerAuth
// @Success 200 {array} dto.Package
// @Failure 500 {object} dto.ErrorResponse
// @Router /packages [get]
func (h *Handler) Packages(c *gin.Context) {
	out, err := h.svc.Packages(c.Request.Context())
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Journey godoc
// @Summary List fertility-journey timeline steps
// @Tags catalog
// @Produce json
// @Security BearerAuth
// @Success 200 {array} dto.JourneyStep
// @Failure 500 {object} dto.ErrorResponse
// @Router /journey [get]
func (h *Handler) Journey(c *gin.Context) {
	out, err := h.svc.Journey(c.Request.Context())
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Articles godoc
// @Summary List educational articles
// @Tags content
// @Produce json
// @Security BearerAuth
// @Success 200 {array} dto.Article
// @Failure 500 {object} dto.ErrorResponse
// @Router /articles [get]
func (h *Handler) Articles(c *gin.Context) {
	out, err := h.svc.Articles(c.Request.Context())
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Article godoc
// @Summary Get a single article by id
// @Tags content
// @Produce json
// @Security BearerAuth
// @Param id path string true "Article id"
// @Success 200 {object} dto.Article
// @Failure 404 {object} dto.ErrorResponse
// @Router /articles/{id} [get]
func (h *Handler) Article(c *gin.Context) {
	out, err := h.svc.Article(c.Request.Context(), c.Param("id"))
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Tests godoc
// @Summary List recommended diagnostic tests
// @Tags catalog
// @Produce json
// @Security BearerAuth
// @Success 200 {array} dto.LabTest
// @Failure 500 {object} dto.ErrorResponse
// @Router /tests [get]
func (h *Handler) Tests(c *gin.Context) {
	out, err := h.svc.Tests(c.Request.Context())
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Quiz godoc
// @Summary List screening-quiz questions
// @Tags content
// @Produce json
// @Security BearerAuth
// @Success 200 {array} dto.QuizQuestion
// @Failure 500 {object} dto.ErrorResponse
// @Router /quiz [get]
func (h *Handler) Quiz(c *gin.Context) {
	out, err := h.svc.QuizQuestions(c.Request.Context())
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Clinics godoc
// @Summary List verified clinics plus the transparency banner
// @Tags catalog
// @Produce json
// @Security BearerAuth
// @Success 200 {object} dto.ClinicsResponse
// @Failure 500 {object} dto.ErrorResponse
// @Router /clinics [get]
func (h *Handler) Clinics(c *gin.Context) {
	out, err := h.svc.Clinics(c.Request.Context())
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Reports godoc
// @Summary List the user's uploaded reports plus the doctor's note
// @Tags records
// @Produce json
// @Security BearerAuth
// @Success 200 {object} dto.ReportsResponse
// @Failure 500 {object} dto.ErrorResponse
// @Router /reports [get]
func (h *Handler) Reports(c *gin.Context) {
	out, err := h.svc.Reports(c.Request.Context(), c.GetString(auth.CtxUserID))
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Prescription godoc
// @Summary Get the user's digital e-prescription
// @Tags records
// @Produce json
// @Security BearerAuth
// @Success 200 {object} dto.Prescription
// @Failure 404 {object} dto.ErrorResponse
// @Router /prescription [get]
func (h *Handler) Prescription(c *gin.Context) {
	out, err := h.svc.Prescription(c.Request.Context(), c.GetString(auth.CtxUserID))
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Profile godoc
// @Summary Get the user's profile
// @Tags account
// @Produce json
// @Security BearerAuth
// @Success 200 {object} dto.UserProfile
// @Failure 404 {object} dto.ErrorResponse
// @Router /profile [get]
func (h *Handler) Profile(c *gin.Context) {
	out, err := h.svc.Profile(c.Request.Context(), c.GetString(auth.CtxUserID))
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Chat godoc
// @Summary Get the user's care-coordinator thread
// @Tags chat
// @Produce json
// @Security BearerAuth
// @Success 200 {object} dto.ChatResponse
// @Failure 500 {object} dto.ErrorResponse
// @Router /chat [get]
func (h *Handler) Chat(c *gin.Context) {
	out, err := h.svc.Chat(c.Request.Context(), c.GetString(auth.CtxUserID))
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// ChatReply godoc
// @Summary Send a message and get the next coordinator reply
// @Tags chat
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param body body dto.ChatReplyRequest true "User message + turn index"
// @Success 200 {object} dto.ChatReplyResponse
// @Failure 400 {object} dto.ErrorResponse
// @Router /chat/reply [post]
func (h *Handler) ChatReply(c *gin.Context) {
	var body dto.ChatReplyRequest
	if err := c.ShouldBindJSON(&body); err != nil {
		h.fail(c, service.ErrValidation)
		return
	}
	out, err := h.svc.ChatReply(c.Request.Context(), body.Turn)
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}
