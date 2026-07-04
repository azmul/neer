package api

import (
	"net/http"

	"github.com/gin-gonic/gin"

	"neer-backend/internal/auth"
	"neer-backend/internal/dto"
	"neer-backend/internal/service"
)

// Appointments godoc
// @Summary List the user's appointments
// @Tags booking
// @Produce json
// @Security BearerAuth
// @Success 200 {array} dto.Appointment
// @Router /appointments [get]
func (h *Handler) Appointments(c *gin.Context) {
	out, err := h.svc.Appointments(c.Request.Context(), c.GetString(auth.CtxUserID))
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// BookAppointment godoc
// @Summary Book a consultation (persists a real appointment)
// @Tags booking
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param body body dto.BookRequest true "Doctor + slot + mode"
// @Success 201 {object} dto.Appointment
// @Failure 400 {object} dto.ErrorResponse
// @Router /appointments [post]
func (h *Handler) BookAppointment(c *gin.Context) {
	var body dto.BookRequest
	if err := c.ShouldBindJSON(&body); err != nil {
		h.fail(c, service.ErrValidation)
		return
	}
	out, err := h.svc.BookAppointment(c.Request.Context(), c.GetString(auth.CtxUserID), body)
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusCreated, out)
}

// CancelAppointment godoc
// @Summary Cancel an appointment
// @Tags booking
// @Produce json
// @Security BearerAuth
// @Param id path string true "Appointment id"
// @Success 204
// @Failure 404 {object} dto.ErrorResponse
// @Router /appointments/{id} [delete]
func (h *Handler) CancelAppointment(c *gin.Context) {
	err := h.svc.CancelAppointment(c.Request.Context(), c.GetString(auth.CtxUserID), c.Param("id"))
	if err != nil {
		h.fail(c, err)
		return
	}
	c.Status(http.StatusNoContent)
}

// UploadReport godoc
// @Summary Upload a report file (PDF/JPG/PNG)
// @Tags records
// @Accept multipart/form-data
// @Produce json
// @Security BearerAuth
// @Param file formData file true "Report file"
// @Param title formData string false "Title"
// @Success 201 {object} dto.ReportFile
// @Failure 400 {object} dto.ErrorResponse
// @Router /reports [post]
func (h *Handler) UploadReport(c *gin.Context) {
	fileHeader, err := c.FormFile("file")
	if err != nil {
		h.fail(c, service.ErrValidation)
		return
	}
	f, err := fileHeader.Open()
	if err != nil {
		h.fail(c, service.ErrValidation)
		return
	}
	defer f.Close()

	contentType := fileHeader.Header.Get("Content-Type")
	out, err := h.svc.UploadReport(
		c.Request.Context(), c.GetString(auth.CtxUserID),
		c.PostForm("title"), contentType, f,
	)
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusCreated, out)
}

// GetReportFile godoc
// @Summary Download a report's uploaded file
// @Tags records
// @Produce application/octet-stream
// @Security BearerAuth
// @Param id path string true "Report id"
// @Success 200 {file} binary
// @Failure 404 {object} dto.ErrorResponse
// @Router /reports/{id}/file [get]
func (h *Handler) GetReportFile(c *gin.Context) {
	rc, contentType, err := h.svc.OpenReportFile(
		c.Request.Context(), c.GetString(auth.CtxUserID), c.Param("id"),
	)
	if err != nil {
		h.fail(c, err)
		return
	}
	defer rc.Close()
	if contentType == "" {
		contentType = "application/octet-stream"
	}
	c.DataFromReader(http.StatusOK, -1, contentType, rc, nil)
}

// StartCall godoc
// @Summary Start/join the video consultation for an appointment
// @Description Returns a Daily.co room URL + meeting token (creates the room on first join).
// @Tags booking
// @Produce json
// @Security BearerAuth
// @Param id path string true "Appointment id"
// @Success 200 {object} dto.CallSession
// @Failure 400 {object} dto.ErrorResponse
// @Failure 404 {object} dto.ErrorResponse
// @Router /appointments/{id}/call [post]
func (h *Handler) StartCall(c *gin.Context) {
	out, err := h.svc.StartCall(
		c.Request.Context(),
		c.GetString(auth.CtxUserID),
		c.GetString(auth.CtxPhone),
		c.Param("id"),
	)
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// DailyLogs godoc
// @Summary List the user's daily check-ins
// @Tags journal
// @Produce json
// @Security BearerAuth
// @Success 200 {array} dto.DailyLog
// @Router /logs [get]
func (h *Handler) DailyLogs(c *gin.Context) {
	out, err := h.svc.DailyLogs(c.Request.Context(), c.GetString(auth.CtxUserID))
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// CreateDailyLog godoc
// @Summary Record a daily symptom/mood check-in
// @Tags journal
// @Accept json
// @Produce json
// @Security BearerAuth
// @Param body body dto.DailyLogRequest true "Check-in"
// @Success 201 {object} dto.DailyLog
// @Failure 400 {object} dto.ErrorResponse
// @Router /logs [post]
func (h *Handler) CreateDailyLog(c *gin.Context) {
	var body dto.DailyLogRequest
	if err := c.ShouldBindJSON(&body); err != nil {
		h.fail(c, service.ErrValidation)
		return
	}
	out, err := h.svc.CreateDailyLog(c.Request.Context(), c.GetString(auth.CtxUserID), body)
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusCreated, out)
}

// Medications godoc
// @Summary List medication reminders with today's taken count + adherence
// @Tags medications
// @Produce json
// @Security BearerAuth
// @Success 200 {object} dto.MedicationsResponse
// @Router /medications [get]
func (h *Handler) Medications(c *gin.Context) {
	out, err := h.svc.Medications(c.Request.Context(), c.GetString(auth.CtxUserID))
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// MarkDoseTaken godoc
// @Summary Mark a medication dose taken for today
// @Tags medications
// @Produce json
// @Security BearerAuth
// @Param id path string true "Reminder id"
// @Success 200 {object} dto.Medication2
// @Failure 404 {object} dto.ErrorResponse
// @Router /medications/{id}/taken [post]
func (h *Handler) MarkDoseTaken(c *gin.Context) {
	out, err := h.svc.MarkDoseTaken(c.Request.Context(), c.GetString(auth.CtxUserID), c.Param("id"))
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}

// Today godoc
// @Summary Home aggregate: check-in status, meds due/taken, next appointment
// @Tags home
// @Produce json
// @Security BearerAuth
// @Success 200 {object} dto.Today
// @Router /today [get]
func (h *Handler) Today(c *gin.Context) {
	out, err := h.svc.Today(c.Request.Context(), c.GetString(auth.CtxUserID))
	if err != nil {
		h.fail(c, err)
		return
	}
	c.JSON(http.StatusOK, out)
}
