package auth

import (
	"testing"
	"time"
)

func TestGenerateParseRoundTrip(t *testing.T) {
	svc := NewService("test-secret", time.Hour)
	tok, err := svc.Generate("user-1", "+8801700000000", RoleDoctor)
	if err != nil {
		t.Fatalf("generate: %v", err)
	}
	claims, err := svc.Parse(tok)
	if err != nil {
		t.Fatalf("parse: %v", err)
	}
	if claims.UserID != "user-1" || claims.Phone != "+8801700000000" || claims.Role != RoleDoctor {
		t.Fatalf("claims mismatch: %+v", claims)
	}
}

func TestParseRejectsExpiredToken(t *testing.T) {
	svc := NewService("test-secret", -time.Minute) // already expired
	tok, _ := svc.Generate("user-1", "p", RolePatient)
	if _, err := svc.Parse(tok); err == nil {
		t.Fatal("expected expired token to be rejected")
	}
}

func TestParseRejectsWrongSecret(t *testing.T) {
	tok, _ := NewService("secret-a", time.Hour).Generate("user-1", "p", RolePatient)
	if _, err := NewService("secret-b", time.Hour).Parse(tok); err == nil {
		t.Fatal("expected token signed with a different secret to be rejected")
	}
}

func TestCodeHashing(t *testing.T) {
	h := HashCode("123456")
	if h == "123456" || len(h) != 64 {
		t.Fatalf("unexpected hash: %q", h)
	}
	if !CodeMatches("123456", h) {
		t.Fatal("expected matching code to verify")
	}
	if CodeMatches("000000", h) {
		t.Fatal("expected non-matching code to fail")
	}
}
