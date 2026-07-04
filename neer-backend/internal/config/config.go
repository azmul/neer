// Package config loads the application's runtime configuration from
// environment variables. Defaults are tuned for local development.
package config

import (
	"errors"
	"fmt"
	"os"
	"strings"
	"time"
)

// Config holds every tunable the API and worker need at runtime.
type Config struct {
	Env         string // "dev" | "prod"
	HTTPAddr    string
	DatabaseURL string

	// Object storage (S3-compatible).
	S3Endpoint      string
	S3Region        string
	S3AccessKey     string
	S3SecretKey     string
	S3BucketReports string
	S3UsePathStyle  bool

	// Auth.
	PasetoSymmetricKeyHex string // 64 hex chars (32 bytes)
	AccessTokenTTL        time.Duration
	RefreshTokenTTL       time.Duration

	// CORS — fully-qualified origins.
	CORSOrigins []string
}

// Load reads the environment, applies defaults, and validates required keys.
// Returns the first error encountered.
func Load() (*Config, error) {
	cfg := &Config{
		Env:                   getenv("ENV", "dev"),
		HTTPAddr:              getenv("HTTP_ADDR", ":8080"),
		DatabaseURL:           getenv("DATABASE_URL", "postgres://neer:neer@localhost:5432/neer?sslmode=disable"),
		S3Endpoint:            getenv("S3_ENDPOINT", "http://localhost:9000"),
		S3Region:              getenv("S3_REGION", "us-east-1"),
		S3AccessKey:           getenv("S3_ACCESS_KEY", "neeradmin"),
		S3SecretKey:           getenv("S3_SECRET_KEY", "neeradmin"),
		S3BucketReports:       getenv("S3_BUCKET_REPORTS", "neer-reports"),
		S3UsePathStyle:        getenv("S3_USE_PATH_STYLE", "true") == "true",
		PasetoSymmetricKeyHex: getenv("PASETO_SYMMETRIC_KEY", ""),
		CORSOrigins:           splitCSV(getenv("CORS_ORIGINS", "")),
	}

	var err error
	if cfg.AccessTokenTTL, err = parseDur("ACCESS_TOKEN_TTL", "15m"); err != nil {
		return nil, err
	}
	if cfg.RefreshTokenTTL, err = parseDur("REFRESH_TOKEN_TTL", "720h"); err != nil {
		return nil, err
	}

	if cfg.PasetoSymmetricKeyHex == "" {
		return nil, errors.New("PASETO_SYMMETRIC_KEY is required")
	}
	if len(cfg.PasetoSymmetricKeyHex) != 64 {
		return nil, fmt.Errorf("PASETO_SYMMETRIC_KEY must be 64 hex chars (32 bytes); got %d", len(cfg.PasetoSymmetricKeyHex))
	}

	return cfg, nil
}

func getenv(k, def string) string {
	if v, ok := os.LookupEnv(k); ok && v != "" {
		return v
	}
	return def
}

func parseDur(k, def string) (time.Duration, error) {
	d, err := time.ParseDuration(getenv(k, def))
	if err != nil {
		return 0, fmt.Errorf("invalid duration for %s: %w", k, err)
	}
	return d, nil
}

func splitCSV(s string) []string {
	if s == "" {
		return nil
	}
	parts := strings.Split(s, ",")
	out := make([]string, 0, len(parts))
	for _, p := range parts {
		if t := strings.TrimSpace(p); t != "" {
			out = append(out, t)
		}
	}
	return out
}
