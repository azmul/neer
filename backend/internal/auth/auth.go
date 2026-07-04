// Package auth provides JWT issuance/validation, OTP + id generation, and the
// Gin middleware that guards protected routes.
package auth

import (
	"crypto/rand"
	"crypto/sha256"
	"crypto/subtle"
	"encoding/hex"
	"errors"
	"fmt"
	"math/big"
	"time"

	"github.com/golang-jwt/jwt/v5"
)

// Roles.
const (
	RolePatient = "patient"
	RoleDoctor  = "doctor"
	RoleAdmin   = "admin"
)

// Service signs and verifies access tokens.
type Service struct {
	secret []byte
	ttl    time.Duration
}

// NewService builds a Service with the given HS256 secret and token lifetime.
func NewService(secret string, ttl time.Duration) *Service {
	return &Service{secret: []byte(secret), ttl: ttl}
}

// Claims is the decoded identity carried by an access token.
type Claims struct {
	UserID string
	Phone  string
	Role   string
}

// Generate mints a signed token carrying the user id, phone, and role.
func (s *Service) Generate(userID, phone, role string) (string, error) {
	now := time.Now()
	claims := jwt.MapClaims{
		"sub":   userID,
		"phone": phone,
		"role":  role,
		"iat":   now.Unix(),
		"exp":   now.Add(s.ttl).Unix(),
	}
	return jwt.NewWithClaims(jwt.SigningMethodHS256, claims).SignedString(s.secret)
}

// Parse validates a token and returns its claims.
func (s *Service) Parse(tokenStr string) (Claims, error) {
	token, err := jwt.Parse(tokenStr, func(t *jwt.Token) (any, error) {
		if _, ok := t.Method.(*jwt.SigningMethodHMAC); !ok {
			return Claims{}, fmt.Errorf("unexpected signing method: %v", t.Header["alg"])
		}
		return s.secret, nil
	})
	if err != nil {
		return Claims{}, err
	}
	mc, ok := token.Claims.(jwt.MapClaims)
	if !ok || !token.Valid {
		return Claims{}, errors.New("invalid token")
	}
	sub, _ := mc["sub"].(string)
	if sub == "" {
		return Claims{}, errors.New("token missing subject")
	}
	role, _ := mc["role"].(string)
	if role == "" {
		role = RolePatient
	}
	phone, _ := mc["phone"].(string)
	return Claims{UserID: sub, Phone: phone, Role: role}, nil
}

// NewID returns a random 128-bit hex identifier (for new users).
func NewID() string {
	b := make([]byte, 16)
	_, _ = rand.Read(b)
	return hex.EncodeToString(b)
}

// NewOTP returns a random 6-digit numeric code (zero-padded).
func NewOTP() string {
	n, err := rand.Int(rand.Reader, big.NewInt(1000000))
	if err != nil {
		return "000000"
	}
	return fmt.Sprintf("%06d", n.Int64())
}

// HashCode returns a hex SHA-256 of an OTP code, so codes are never stored in
// plaintext.
func HashCode(code string) string {
	sum := sha256.Sum256([]byte(code))
	return hex.EncodeToString(sum[:])
}

// CodeMatches compares a plaintext code against a stored hash in constant time.
func CodeMatches(code, hash string) bool {
	return subtle.ConstantTimeCompare([]byte(HashCode(code)), []byte(hash)) == 1
}
