package auth

import (
	"crypto/rand"
	"encoding/base64"
	"errors"
	"fmt"
	"time"

	"aidanwoods.dev/go-paseto"
	"golang.org/x/crypto/bcrypt"
)

// TokenMaker mints and verifies PASETO v4 local access tokens and generates
// opaque refresh secrets.
type TokenMaker struct {
	key        paseto.V4SymmetricKey
	accessTTL  time.Duration
	refreshTTL time.Duration
}

// NewTokenMaker builds a maker from a 64-char hex symmetric key.
func NewTokenMaker(hexKey string, accessTTL, refreshTTL time.Duration) (*TokenMaker, error) {
	key, err := paseto.V4SymmetricKeyFromHex(hexKey)
	if err != nil {
		return nil, fmt.Errorf("paseto key: %w", err)
	}
	return &TokenMaker{key: key, accessTTL: accessTTL, refreshTTL: refreshTTL}, nil
}

func (m *TokenMaker) AccessTTL() time.Duration  { return m.accessTTL }
func (m *TokenMaker) RefreshTTL() time.Duration { return m.refreshTTL }

// MintAccess returns a signed+encrypted access token for the account.
func (m *TokenMaker) MintAccess(a Account, now time.Time) string {
	t := paseto.NewToken()
	t.SetIssuedAt(now)
	t.SetNotBefore(now)
	t.SetExpiration(now.Add(m.accessTTL))
	t.SetString("account_id", a.ID)
	t.SetString("anon_id", a.AnonID)
	return t.V4Encrypt(m.key, nil)
}

// ErrInvalidToken is returned for any malformed/expired access token.
var ErrInvalidToken = errors.New("invalid token")

// VerifyAccess parses an access token and returns the embedded account.
func (m *TokenMaker) VerifyAccess(token string) (Account, error) {
	parser := paseto.NewParser() // enforces NotExpired + IssuedAt/NotBefore by default
	t, err := parser.ParseV4Local(m.key, token, nil)
	if err != nil {
		return Account{}, ErrInvalidToken
	}
	id, err := t.GetString("account_id")
	if err != nil {
		return Account{}, ErrInvalidToken
	}
	anon, _ := t.GetString("anon_id")
	return Account{ID: id, AnonID: anon}, nil
}

// newRefreshSecret returns a URL-safe 256-bit random secret.
func newRefreshSecret() (string, error) {
	b := make([]byte, 32)
	if _, err := rand.Read(b); err != nil {
		return "", err
	}
	return base64.RawURLEncoding.EncodeToString(b), nil
}

// hashRefresh bcrypts a refresh secret for at-rest storage.
func hashRefresh(secret string) ([]byte, error) {
	return bcrypt.GenerateFromPassword([]byte(secret), bcrypt.DefaultCost)
}

// compareRefresh checks a presented secret against a stored bcrypt hash.
func compareRefresh(hash []byte, secret string) bool {
	return bcrypt.CompareHashAndPassword(hash, []byte(secret)) == nil
}
