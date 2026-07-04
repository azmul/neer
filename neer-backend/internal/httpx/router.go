// Package httpx wires the HTTP layer: chi router, middlewares, and the
// /healthz probe. Domain modules attach their routes via [Routes].
package httpx

import (
	"context"
	"log/slog"
	"net/http"
	"time"

	"github.com/go-chi/chi/v5"
	"github.com/go-chi/chi/v5/middleware"
	"github.com/go-chi/cors"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/azmul/neer-backend/internal/config"
)

// Routes is implemented by domain modules to register their handlers
// under the versioned /v1 mount point.
type Routes interface {
	Register(r chi.Router)
}

// NewRouter assembles the API router from an already-open pool and the
// per-domain modules built by the composition root (cmd/api/main.go). It
// attaches the standard middleware stack and mounts /healthz + /v1/*.
func NewRouter(logger *slog.Logger, cfg *config.Config, pool *pgxpool.Pool, modules ...Routes) http.Handler {
	r := chi.NewRouter()

	// ── Middlewares ──────────────────────────────────────────────────
	r.Use(middleware.RequestID)
	r.Use(middleware.RealIP)
	r.Use(slogRequestLogger(logger))
	r.Use(middleware.Recoverer)
	r.Use(middleware.Timeout(30 * time.Second))
	r.Use(cors.Handler(cors.Options{
		AllowedOrigins:   cfg.CORSOrigins,
		AllowedMethods:   []string{"GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"},
		AllowedHeaders:   []string{"Authorization", "Content-Type", "X-Request-ID"},
		ExposedHeaders:   []string{"X-Request-ID"},
		AllowCredentials: false,
		MaxAge:           300,
	}))

	// ── Health ───────────────────────────────────────────────────────
	r.Get("/healthz", func(w http.ResponseWriter, req *http.Request) {
		// Cheap liveness — only checks the pgx pool can acquire a conn.
		ctx, cancel := context.WithTimeout(req.Context(), 2*time.Second)
		defer cancel()
		if err := pool.Ping(ctx); err != nil {
			WriteError(w, http.StatusServiceUnavailable, "db_unreachable", err.Error())
			return
		}
		WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
	})

	// ── Versioned API ────────────────────────────────────────────────
	r.Route("/v1", func(api chi.Router) {
		for _, m := range modules {
			m.Register(api)
		}
	})

	return r
}

// slogRequestLogger emits one structured line per request.
func slogRequestLogger(logger *slog.Logger) func(next http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			start := time.Now()
			ww := middleware.NewWrapResponseWriter(w, r.ProtoMajor)
			next.ServeHTTP(ww, r)
			logger.Info("http",
				"method", r.Method,
				"path", r.URL.Path,
				"status", ww.Status(),
				"bytes", ww.BytesWritten(),
				"dur_ms", time.Since(start).Milliseconds(),
				"req_id", middleware.GetReqID(r.Context()),
			)
		})
	}
}
