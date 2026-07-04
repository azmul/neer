package auth

import (
	"net/http"
	"strings"

	"github.com/azmul/neer-backend/internal/httpx"
)

// Middleware authenticates requests using the access token's Bearer header.
type Middleware struct {
	maker *TokenMaker
}

func NewMiddleware(maker *TokenMaker) *Middleware { return &Middleware{maker: maker} }

// Require rejects requests without a valid access token; on success it injects
// the authenticated [Account] into the request context (read via AccountFrom).
func (m *Middleware) Require(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		token, ok := bearer(r)
		if !ok {
			httpx.WriteError(w, http.StatusUnauthorized, "missing_token", "Authorization: Bearer <token> required")
			return
		}
		acct, err := m.maker.VerifyAccess(token)
		if err != nil {
			httpx.WriteError(w, http.StatusUnauthorized, "invalid_token", "access token invalid or expired")
			return
		}
		next.ServeHTTP(w, r.WithContext(withAccount(r.Context(), acct)))
	})
}

// bearer extracts the token from an "Authorization: Bearer …" header.
func bearer(r *http.Request) (string, bool) {
	h := r.Header.Get("Authorization")
	const p = "Bearer "
	if len(h) <= len(p) || !strings.EqualFold(h[:len(p)], p) {
		return "", false
	}
	return strings.TrimSpace(h[len(p):]), true
}
