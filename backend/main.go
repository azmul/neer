// Command neer-backend is the REST API for the নীড় (Neer) fertility-care app.
//
// It loads configuration, connects to PostgreSQL, migrates + seeds the catalog,
// and serves the JSON endpoints the Flutter client consumes.
package main

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"neer-backend/internal/api"
	"neer-backend/internal/auth"
	"neer-backend/internal/config"
	"neer-backend/internal/database"
	"neer-backend/internal/service"
	"neer-backend/internal/storage"
	"neer-backend/internal/store"
	"neer-backend/internal/video"
)

// @title           নীড় (Neer) Backend API
// @version         1.0
// @description     REST API for the নীড় fertility-care app (Gin + GORM + PostgreSQL).
// @description     Auth: POST /auth/request-otp then /auth/verify-otp to get a token, then click "Authorize" and paste `Bearer <token>`.
// @BasePath        /api/v1
// @securityDefinitions.apikey  BearerAuth
// @in                          header
// @name                        Authorization
func main() {
	log := slog.New(slog.NewJSONHandler(os.Stdout, nil))

	cfg := config.Load()

	db, err := database.Connect(cfg.DatabaseURL)
	if err != nil {
		log.Error("database connect failed", "err", err)
		os.Exit(1)
	}
	if err := database.Migrate(db); err != nil {
		log.Error("database migrate failed", "err", err)
		os.Exit(1)
	}
	if err := database.SeedCatalog(db, log); err != nil {
		log.Error("catalog seed failed", "err", err)
		os.Exit(1)
	}

	st := store.New(db)
	authSvc := auth.NewService(cfg.JWTSecret, cfg.TokenTTL)
	videoProvider := video.New(cfg.DailyAPIKey, cfg.DailyDomain)
	mediaStore := storage.NewLocal(cfg.MediaDir)
	svc := service.New(st, authSvc, videoProvider, mediaStore, cfg, log)
	handler := api.New(svc, authSvc, cfg, log)
	engine := api.Router(handler, authSvc, cfg.AllowedOrigins)
	engine.MaxMultipartMemory = int64(cfg.MaxUploadMB) << 20

	srv := &http.Server{
		Addr:         ":" + cfg.Port,
		Handler:      engine,
		ReadTimeout:  cfg.ReadTimeout,
		WriteTimeout: cfg.WriteTimeout,
		IdleTimeout:  cfg.IdleTimeout,
	}

	go func() {
		log.Info("neer-backend listening", "port", cfg.Port, "env", cfg.AppEnv)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			log.Error("server error", "err", err)
			os.Exit(1)
		}
	}()

	// Graceful shutdown on SIGINT/SIGTERM.
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit
	log.Info("shutting down")

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := srv.Shutdown(ctx); err != nil {
		log.Error("graceful shutdown failed", "err", err)
	}
}
