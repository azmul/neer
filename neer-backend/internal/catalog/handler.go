package catalog

import (
	"errors"
	"net/http"

	"github.com/go-chi/chi/v5"

	"github.com/azmul/neer-backend/internal/httpx"
)

// Handler exposes the catalog over HTTP. Implements httpx.Routes.
type Handler struct {
	svc *Service
}

func NewHandler(svc *Service) *Handler { return &Handler{svc: svc} }

// Register mounts the public catalog routes under /v1/catalog.
func (h *Handler) Register(r chi.Router) {
	r.Route("/catalog", func(c chi.Router) {
		c.Get("/doctors", h.doctors)
		c.Get("/slots", h.slots)
		c.Get("/packages", h.packages)
		c.Get("/tests", h.tests)
		c.Get("/clinics", h.clinics)
		c.Get("/articles", h.articles)
		c.Get("/articles/{id}", h.article)
	})
}

func (h *Handler) doctors(w http.ResponseWriter, r *http.Request) {
	data, err := h.svc.Doctors(r.Context())
	respond(w, data, err)
}

func (h *Handler) slots(w http.ResponseWriter, r *http.Request) {
	data, err := h.svc.Slots(r.Context())
	respond(w, data, err)
}

func (h *Handler) packages(w http.ResponseWriter, r *http.Request) {
	data, err := h.svc.Packages(r.Context())
	respond(w, data, err)
}

func (h *Handler) tests(w http.ResponseWriter, r *http.Request) {
	data, err := h.svc.Tests(r.Context())
	respond(w, data, err)
}

func (h *Handler) clinics(w http.ResponseWriter, r *http.Request) {
	data, err := h.svc.Clinics(r.Context())
	respond(w, data, err)
}

func (h *Handler) articles(w http.ResponseWriter, r *http.Request) {
	data, err := h.svc.Articles(r.Context())
	respond(w, data, err)
}

func (h *Handler) article(w http.ResponseWriter, r *http.Request) {
	id := chi.URLParam(r, "id")
	a, err := h.svc.Article(r.Context(), id)
	if errors.Is(err, ErrNotFound) {
		httpx.WriteError(w, http.StatusNotFound, "not_found", "article not found")
		return
	}
	if err != nil {
		httpx.WriteError(w, http.StatusInternalServerError, "internal", err.Error())
		return
	}
	httpx.WriteJSON(w, http.StatusOK, a)
}

// respond wraps the list endpoints: 500 on error, else 200 with a
// `{ "data": [...] }` envelope so the payload shape is uniform and can grow
// (paging cursors, etc.) without breaking clients.
func respond[T any](w http.ResponseWriter, data []T, err error) {
	if err != nil {
		httpx.WriteError(w, http.StatusInternalServerError, "internal", err.Error())
		return
	}
	if data == nil {
		data = []T{}
	}
	httpx.WriteJSON(w, http.StatusOK, map[string]any{"data": data})
}
