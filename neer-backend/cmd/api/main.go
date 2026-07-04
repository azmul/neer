// Package main is the API + WebSocket server for the নীড় mobile app.
//
// This file is the composition root: it loads config, opens shared resources
// (pgx pool, token maker), constructs each domain module (handler → service →
// repository), and hands them to the HTTP router.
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

	"github.com/azmul/neer-backend/internal/auth"
	"github.com/azmul/neer-backend/internal/catalog"
	"github.com/azmul/neer-backend/internal/config"
	"github.com/azmul/neer-backend/internal/db"
	"github.com/azmul/neer-backend/internal/httpx"
)

func main() {
	logger := slog.New(slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{Level: slog.LevelInfo}))
	slog.SetDefault(logger)

	if err := run(logger); err != nil {
		logger.Error("fatal", "err", err)
		os.Exit(1)
	}
}

func run(logger *slog.Logger) error {
	cfg, err := config.Load()
	if err != nil {
		return err
	}

	ctx := context.Background()
	pool, err := db.OpenPool(ctx, cfg.DatabaseURL)
	if err != nil {
		return err
	}
	defer pool.Close()
	logger.Info("db pool ready")

	// ── Shared services ──────────────────────────────────────────────
	maker, err := auth.NewTokenMaker(cfg.PasetoSymmetricKeyHex, cfg.AccessTokenTTL, cfg.RefreshTokenTTL)
	if err != nil {
		return err
	}
	authMW := auth.NewMiddleware(maker)

	// ── Domain modules (handler → service → repository) ──────────────
	authModule := auth.NewHandler(
		auth.NewService(auth.NewRepository(pool), maker),
		authMW,
	)
	catalogModule := catalog.NewHandler(
		catalog.NewService(catalog.NewRepository(pool)),
	)

	router := httpx.NewRouter(logger, cfg, pool, authModule, catalogModule)

	srv := &http.Server{
		Addr:              cfg.HTTPAddr,
		Handler:           router,
		ReadHeaderTimeout: 10 * time.Second,
		IdleTimeout:       60 * time.Second,
	}

	// Graceful shutdown on SIGINT/SIGTERM.
	errCh := make(chan error, 1)
	go func() {
		logger.Info("api listening", "addr", cfg.HTTPAddr, "env", cfg.Env)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			errCh <- err
		}
	}()

	sig := make(chan os.Signal, 1)
	signal.Notify(sig, syscall.SIGINT, syscall.SIGTERM)
	select {
	case err := <-errCh:
		return err
	case <-sig:
		logger.Info("shutdown signal received")
		shutCtx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
		defer cancel()
		if err := srv.Shutdown(shutCtx); err != nil {
			return err
		}
		logger.Info("api stopped")
		return nil
	}
}
