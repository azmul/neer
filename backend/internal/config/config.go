// Package config loads runtime configuration from the environment.
package config

import (
	"log"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/joho/godotenv"
)

// Config holds the backend's runtime settings.
type Config struct {
	AppEnv      string // "development" | "production"
	DatabaseURL string
	Port        string

	JWTSecret string
	TokenTTL  time.Duration
	OTPTTL    time.Duration

	// OTP anti-abuse.
	OTPMaxAttempts int
	OTPResendEvery time.Duration

	// HTTP server hardening.
	ReadTimeout  time.Duration
	WriteTimeout time.Duration
	IdleTimeout  time.Duration

	// CORS allowed origins ("*" for all — dev only).
	AllowedOrigins []string

	// Daily.co video. When DailyAPIKey is empty, a dev stub is used.
	DailyAPIKey string
	DailyDomain string // e.g. https://<subdomain>.daily.co (for the stub URL)

	// Media storage (uploaded reports/files).
	MediaDir    string
	MaxUploadMB int
}

// IsProduction reports whether the app runs in production mode.
func (c Config) IsProduction() bool { return c.AppEnv == "production" }

// Load reads configuration from a .env file (if present) and the environment,
// falling back to sensible local defaults. In production it fails fast when a
// strong JWT secret is not provided.
func Load() Config {
	_ = godotenv.Load() // best-effort; real env vars still win

	cfg := Config{
		AppEnv:      getenv("APP_ENV", "development"),
		DatabaseURL: getenv("DATABASE_URL", "postgres://localhost:5432/neer?sslmode=disable"),
		Port:        getenv("PORT", "8080"),
		JWTSecret:   os.Getenv("JWT_SECRET"),

		TokenTTL:       getdur("TOKEN_TTL", 30*24*time.Hour),
		OTPTTL:         getdur("OTP_TTL", 5*time.Minute),
		OTPMaxAttempts: getint("OTP_MAX_ATTEMPTS", 5),
		OTPResendEvery: getdur("OTP_RESEND_EVERY", 60*time.Second),

		ReadTimeout:  getdur("HTTP_READ_TIMEOUT", 10*time.Second),
		WriteTimeout: getdur("HTTP_WRITE_TIMEOUT", 15*time.Second),
		IdleTimeout:  getdur("HTTP_IDLE_TIMEOUT", 60*time.Second),

		AllowedOrigins: getlist("CORS_ORIGINS", []string{"*"}),

		DailyAPIKey: os.Getenv("DAILY_API_KEY"),
		DailyDomain: getenv("DAILY_DOMAIN", "https://neer.daily.co"),

		MediaDir:    getenv("MEDIA_DIR", "./data/media"),
		MaxUploadMB: getint("MAX_UPLOAD_MB", 15),
	}

	const devSecret = "dev-secret-change-me"
	if cfg.IsProduction() {
		if cfg.JWTSecret == "" || cfg.JWTSecret == devSecret {
			log.Fatal("config: JWT_SECRET must be set to a strong value in production")
		}
	} else if cfg.JWTSecret == "" {
		cfg.JWTSecret = devSecret // dev convenience only
	}

	return cfg
}

func getenv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

func getint(key string, fallback int) int {
	if v := os.Getenv(key); v != "" {
		if n, err := strconv.Atoi(v); err == nil {
			return n
		}
	}
	return fallback
}

func getdur(key string, fallback time.Duration) time.Duration {
	if v := os.Getenv(key); v != "" {
		if d, err := time.ParseDuration(v); err == nil {
			return d
		}
	}
	return fallback
}

func getlist(key string, fallback []string) []string {
	if v := os.Getenv(key); v != "" {
		parts := strings.Split(v, ",")
		for i := range parts {
			parts[i] = strings.TrimSpace(parts[i])
		}
		return parts
	}
	return fallback
}
