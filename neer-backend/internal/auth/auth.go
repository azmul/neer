// Package auth implements anonymous account creation and token issuance.
//
// Privacy model: an account carries no name/email/phone — only a generated
// `নীড়-XXXXX` anon_id. Access tokens are PASETO v4 local (encrypted +
// authenticated); refresh tokens are random secrets stored only as bcrypt
// hashes, so a database leak does not yield usable tokens.
package auth

import "context"

// Account is the minimal anonymous identity.
type Account struct {
	ID     string `json:"accountId"`
	AnonID string `json:"anonId"`
}

// TokenPair is returned by create/refresh.
type TokenPair struct {
	AccessToken  string `json:"accessToken"`
	RefreshToken string `json:"refreshToken"`
	ExpiresInSec int    `json:"expiresInSec"`
}

// AuthResult bundles the account with its fresh tokens.
type AuthResult struct {
	Account
	Tokens TokenPair `json:"tokens"`
}

// ── Request-context plumbing ────────────────────────────────────────────────

type ctxKey int

const accountKey ctxKey = iota

// withAccount returns a child context carrying the authenticated account.
func withAccount(ctx context.Context, a Account) context.Context {
	return context.WithValue(ctx, accountKey, a)
}

// AccountFrom extracts the authenticated account placed by the middleware.
func AccountFrom(ctx context.Context) (Account, bool) {
	a, ok := ctx.Value(accountKey).(Account)
	return a, ok
}
