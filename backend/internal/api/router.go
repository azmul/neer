package api

import (
	"time"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
	swaggerFiles "github.com/swaggo/files"
	ginSwagger "github.com/swaggo/gin-swagger"

	_ "neer-backend/docs" // generated swagger docs
	"neer-backend/internal/auth"
)

// Router builds the configured Gin engine. Everything under /api/v1 except
// /health and /auth/* requires a valid bearer token.
func Router(h *Handler, authSvc *auth.Service, allowedOrigins []string) *gin.Engine {
	r := gin.New()
	r.Use(gin.Recovery(), requestID())

	corsCfg := cors.Config{
		AllowMethods: []string{"GET", "POST", "OPTIONS"},
		AllowHeaders: []string{"Origin", "Content-Type", "Accept", "Authorization"},
		MaxAge:       12 * time.Hour,
	}
	if len(allowedOrigins) == 1 && allowedOrigins[0] == "*" {
		corsCfg.AllowAllOrigins = true // dev default
	} else {
		corsCfg.AllowOrigins = allowedOrigins
	}
	r.Use(cors.New(corsCfg))

	r.GET("/swagger/*any", ginSwagger.WrapHandler(swaggerFiles.Handler))

	v1 := r.Group("/api/v1")
	{
		v1.GET("/health", h.Health)
		v1.POST("/auth/request-otp", h.RequestOTP)
		v1.POST("/auth/verify-otp", h.VerifyOTP)

		authed := v1.Group("")
		authed.Use(authSvc.Required())
		{
			authed.GET("/auth/me", h.Me)
			authed.GET("/doctors", h.Doctors)
			authed.GET("/slots", h.Slots)
			authed.GET("/packages", h.Packages)
			authed.GET("/journey", h.Journey)
			authed.GET("/articles", h.Articles)
			authed.GET("/articles/:id", h.Article)
			authed.GET("/tests", h.Tests)
			authed.GET("/reports", h.Reports)
			authed.POST("/reports", h.UploadReport)
			authed.GET("/reports/:id/file", h.GetReportFile)
			authed.GET("/clinics", h.Clinics)
			authed.GET("/prescription", h.Prescription)
			authed.GET("/profile", h.Profile)
			authed.GET("/quiz", h.Quiz)
			authed.GET("/chat", h.Chat)
			authed.POST("/chat/reply", h.ChatReply)

			authed.GET("/appointments", h.Appointments)
			authed.POST("/appointments", h.BookAppointment)
			authed.DELETE("/appointments/:id", h.CancelAppointment)
			authed.POST("/appointments/:id/call", h.StartCall)

			authed.GET("/logs", h.DailyLogs)
			authed.POST("/logs", h.CreateDailyLog)

			authed.GET("/medications", h.Medications)
			authed.POST("/medications/:id/taken", h.MarkDoseTaken)

			authed.GET("/today", h.Today)
		}
	}

	return r
}
