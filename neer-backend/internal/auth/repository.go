package auth

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/jackc/pgx/v5"

	"github.com/azmul/neer-backend/internal/db"
)

// Repository persists accounts and refresh tokens.
type Repository struct {
	q db.Querier
}

func NewRepository(q db.Querier) *Repository { return &Repository{q: q} }

// ErrAnonIDTaken signals a (rare) anon_id collision so the caller can retry.
var ErrAnonIDTaken = errors.New("anon_id taken")

// CreateAccount inserts a new anonymous account. Returns ErrAnonIDTaken on a
// unique-constraint violation so the service can retry with a fresh id.
func (r *Repository) CreateAccount(ctx context.Context, anonID string) (Account, error) {
	var id string
	err := r.q.QueryRow(ctx,
		`INSERT INTO accounts (anon_id) VALUES ($1) RETURNING id`, anonID).Scan(&id)
	if err != nil {
		if isUniqueViolation(err) {
			return Account{}, ErrAnonIDTaken
		}
		return Account{}, fmt.Errorf("insert account: %w", err)
	}
	return Account{ID: id, AnonID: anonID}, nil
}

// StoreRefresh saves a bcrypt hash of a refresh secret and returns its row id.
func (r *Repository) StoreRefresh(ctx context.Context, accountID string, hash []byte, expiresAt time.Time) (string, error) {
	var id string
	err := r.q.QueryRow(ctx,
		`INSERT INTO refresh_tokens (account_id, token_hash, expires_at)
		 VALUES ($1, $2, $3) RETURNING id`,
		accountID, hash, expiresAt).Scan(&id)
	if err != nil {
		return "", fmt.Errorf("insert refresh: %w", err)
	}
	return id, nil
}

// refreshRow is the stored refresh token state needed for verification.
type refreshRow struct {
	AccountID string
	AnonID    string
	Hash      []byte
	ExpiresAt time.Time
	Revoked   bool
}

// GetRefresh loads a refresh token row (joined to its account) by id.
func (r *Repository) GetRefresh(ctx context.Context, id string) (refreshRow, error) {
	var row refreshRow
	err := r.q.QueryRow(ctx, `
		SELECT rt.account_id, a.anon_id, rt.token_hash, rt.expires_at, (rt.revoked_at IS NOT NULL)
		FROM refresh_tokens rt
		JOIN accounts a ON a.id = rt.account_id
		WHERE rt.id = $1`, id).
		Scan(&row.AccountID, &row.AnonID, &row.Hash, &row.ExpiresAt, &row.Revoked)
	if errors.Is(err, pgx.ErrNoRows) {
		return refreshRow{}, ErrInvalidToken
	}
	if err != nil {
		return refreshRow{}, fmt.Errorf("get refresh: %w", err)
	}
	return row, nil
}

// RevokeRefresh marks a refresh token revoked (used during rotation).
func (r *Repository) RevokeRefresh(ctx context.Context, id string) error {
	_, err := r.q.Exec(ctx,
		`UPDATE refresh_tokens SET revoked_at = now() WHERE id = $1 AND revoked_at IS NULL`, id)
	if err != nil {
		return fmt.Errorf("revoke refresh: %w", err)
	}
	return nil
}

// isUniqueViolation reports whether err is a Postgres 23505.
func isUniqueViolation(err error) bool {
	var pgErr interface{ SQLState() string }
	return errors.As(err, &pgErr) && pgErr.SQLState() == "23505"
}
