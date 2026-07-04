package auth

import (
	"context"
	"crypto/rand"
	"errors"
	"fmt"
	"math/big"
	"strings"
	"time"
)

// nowFunc is overridable in tests; defaults to time.Now.
type nowFunc func() time.Time

// Service orchestrates account creation and token rotation.
type Service struct {
	repo  *Repository
	maker *TokenMaker
	now   nowFunc
}

func NewService(repo *Repository, maker *TokenMaker) *Service {
	return &Service{repo: repo, maker: maker, now: time.Now}
}

// CreateAnonymous provisions a new anonymous account and returns its tokens.
// Retries a few times on the (improbable) anon_id collision.
func (s *Service) CreateAnonymous(ctx context.Context) (AuthResult, error) {
	var acct Account
	var err error
	for attempt := 0; attempt < 5; attempt++ {
		anonID, gErr := generateAnonID()
		if gErr != nil {
			return AuthResult{}, gErr
		}
		acct, err = s.repo.CreateAccount(ctx, anonID)
		if err == nil {
			break
		}
		if !errors.Is(err, ErrAnonIDTaken) {
			return AuthResult{}, err
		}
	}
	if err != nil {
		return AuthResult{}, fmt.Errorf("could not allocate anon id: %w", err)
	}

	tokens, err := s.issueTokens(ctx, acct)
	if err != nil {
		return AuthResult{}, err
	}
	return AuthResult{Account: acct, Tokens: tokens}, nil
}

// Refresh validates a refresh token ("<id>.<secret>"), rotates it, and returns
// a fresh token pair. Old token is revoked (single-use rotation).
func (s *Service) Refresh(ctx context.Context, presented string) (AuthResult, error) {
	id, secret, ok := splitRefresh(presented)
	if !ok {
		return AuthResult{}, ErrInvalidToken
	}
	row, err := s.repo.GetRefresh(ctx, id)
	if err != nil {
		return AuthResult{}, err
	}
	if row.Revoked || s.now().After(row.ExpiresAt) || !compareRefresh(row.Hash, secret) {
		return AuthResult{}, ErrInvalidToken
	}

	// Rotate: revoke the presented token, issue a new pair.
	if err := s.repo.RevokeRefresh(ctx, id); err != nil {
		return AuthResult{}, err
	}
	acct := Account{ID: row.AccountID, AnonID: row.AnonID}
	tokens, err := s.issueTokens(ctx, acct)
	if err != nil {
		return AuthResult{}, err
	}
	return AuthResult{Account: acct, Tokens: tokens}, nil
}

// issueTokens mints an access token and persists a new refresh token.
func (s *Service) issueTokens(ctx context.Context, acct Account) (TokenPair, error) {
	now := s.now()
	access := s.maker.MintAccess(acct, now)

	secret, err := newRefreshSecret()
	if err != nil {
		return TokenPair{}, err
	}
	hash, err := hashRefresh(secret)
	if err != nil {
		return TokenPair{}, err
	}
	rid, err := s.repo.StoreRefresh(ctx, acct.ID, hash, now.Add(s.maker.RefreshTTL()))
	if err != nil {
		return TokenPair{}, err
	}
	return TokenPair{
		AccessToken:  access,
		RefreshToken: rid + "." + secret,
		ExpiresInSec: int(s.maker.AccessTTL().Seconds()),
	}, nil
}

// splitRefresh parses the "<id>.<secret>" wire format.
func splitRefresh(s string) (id, secret string, ok bool) {
	i := strings.IndexByte(s, '.')
	if i <= 0 || i == len(s)-1 {
		return "", "", false
	}
	return s[:i], s[i+1:], true
}

// bengaliDigits maps ASCII 0-9 to Bengali numerals (matches the Flutter `Bn` helper).
var bengaliDigits = [...]rune{'০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'}

// generateAnonID returns a "নীড়-XXXXX" id with 5 random Bengali digits.
func generateAnonID() (string, error) {
	n, err := rand.Int(rand.Reader, big.NewInt(90000))
	if err != nil {
		return "", err
	}
	num := n.Int64() + 10000 // 10000..99999
	var b strings.Builder
	b.WriteString("নীড়-")
	for _, c := range fmt.Sprintf("%d", num) {
		b.WriteRune(bengaliDigits[c-'0'])
	}
	return b.String(), nil
}
