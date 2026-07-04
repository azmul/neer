package auth

import (
	"encoding/json"
	"errors"
	"net/http"

	"github.com/go-chi/chi/v5"

	"github.com/azmul/neer-backend/internal/httpx"
)

// Handler exposes auth over HTTP. Implements httpx.Routes.
type Handler struct {
	svc *Service
	mw  *Middleware
}

func NewHandler(svc *Service, mw *Middleware) *Handler { return &Handler{svc: svc, mw: mw} }

// Register mounts the public auth routes under /v1/auth and a protected
// /v1/me probe that echoes the authenticated account.
func (h *Handler) Register(r chi.Router) {
	r.Route("/auth", func(c chi.Router) {
		c.Post("/anonymous", h.anonymous)
		c.Post("/refresh", h.refresh)
	})
	r.Group(func(g chi.Router) {
		g.Use(h.mw.Require)
		g.Get("/me", h.me)
	})
}

// me returns the account embedded in the validated access token.
func (h *Handler) me(w http.ResponseWriter, r *http.Request) {
	acct, ok := AccountFrom(r.Context())
	if !ok {
		httpx.WriteError(w, http.StatusUnauthorized, "invalid_token", "no account in context")
		return
	}
	httpx.WriteJSON(w, http.StatusOK, acct)
}

func (h *Handler) anonymous(w http.ResponseWriter, r *http.Request) {
	res, err := h.svc.CreateAnonymous(r.Context())
	if err != nil {
		httpx.WriteError(w, http.StatusInternalServerError, "internal", err.Error())
		return
	}
	httpx.WriteJSON(w, http.StatusCreated, res)
}

type refreshRequest struct {
	RefreshToken string `json:"refreshToken"`
}

func (h *Handler) refresh(w http.ResponseWriter, r *http.Request) {
	var req refreshRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil || req.RefreshToken == "" {
		httpx.WriteError(w, http.StatusBadRequest, "bad_request", "refreshToken required")
		return
	}
	res, err := h.svc.Refresh(r.Context(), req.RefreshToken)
	if errors.Is(err, ErrInvalidToken) {
		httpx.WriteError(w, http.StatusUnauthorized, "invalid_token", "refresh token invalid or expired")
		return
	}
	if err != nil {
		httpx.WriteError(w, http.StatusInternalServerError, "internal", err.Error())
		return
	}
	httpx.WriteJSON(w, http.StatusOK, res)
}
