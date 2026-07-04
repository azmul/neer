package auth

import (
	"strings"
	"testing"
	"time"
)

const testKey = "00000000000000000000000000000000000000000000000000000000deadbeef"

func newTestMaker(t *testing.T) *TokenMaker {
	t.Helper()
	m, err := NewTokenMaker(testKey, 15*time.Minute, 720*time.Hour)
	if err != nil {
		t.Fatalf("NewTokenMaker: %v", err)
	}
	return m
}

func TestTokenMaker_RejectsBadKey(t *testing.T) {
	if _, err := NewTokenMaker("tooshort", time.Minute, time.Hour); err == nil {
		t.Fatal("expected error for short key")
	}
}

func TestMintVerify_RoundTrip(t *testing.T) {
	m := newTestMaker(t)
	acct := Account{ID: "acc-123", AnonID: "নীড়-৪৮২১৯"}

	tok := m.MintAccess(acct, time.Now())
	got, err := m.VerifyAccess(tok)
	if err != nil {
		t.Fatalf("VerifyAccess: %v", err)
	}
	if got.ID != acct.ID || got.AnonID != acct.AnonID {
		t.Fatalf("round-trip mismatch: got %+v want %+v", got, acct)
	}
}

func TestVerify_RejectsExpired(t *testing.T) {
	m := newTestMaker(t)
	// Mint as if an hour ago → already past the 15m TTL.
	tok := m.MintAccess(Account{ID: "acc-123"}, time.Now().Add(-time.Hour))
	if _, err := m.VerifyAccess(tok); err == nil {
		t.Fatal("expected expired token to be rejected")
	}
}

func TestVerify_RejectsGarbage(t *testing.T) {
	m := newTestMaker(t)
	for _, bad := range []string{"", "not-a-token", "v4.local.zzzz", "v2.local.abc"} {
		if _, err := m.VerifyAccess(bad); err == nil {
			t.Fatalf("expected rejection for %q", bad)
		}
	}
}

func TestVerify_RejectsForeignKey(t *testing.T) {
	m1 := newTestMaker(t)
	m2, err := NewTokenMaker("ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff", time.Minute, time.Hour)
	if err != nil {
		t.Fatal(err)
	}
	tok := m1.MintAccess(Account{ID: "acc"}, time.Now())
	if _, err := m2.VerifyAccess(tok); err == nil {
		t.Fatal("token minted with key1 must not verify under key2")
	}
}

func TestRefreshSecret_HashCompare(t *testing.T) {
	s1, err := newRefreshSecret()
	if err != nil {
		t.Fatal(err)
	}
	s2, _ := newRefreshSecret()
	if s1 == s2 {
		t.Fatal("refresh secrets must be unique")
	}
	hash, err := hashRefresh(s1)
	if err != nil {
		t.Fatal(err)
	}
	if !compareRefresh(hash, s1) {
		t.Fatal("correct secret should match its hash")
	}
	if compareRefresh(hash, s2) {
		t.Fatal("wrong secret must not match")
	}
}

func TestBearerParsing(t *testing.T) {
	// Exercised indirectly; assert the split helper here for the refresh format.
	id, secret, ok := splitRefresh("the-id.the-secret")
	if !ok || id != "the-id" || secret != "the-secret" {
		t.Fatalf("splitRefresh bad parse: %q %q %v", id, secret, ok)
	}
	for _, bad := range []string{"", "noseparator", ".leading", "trailing."} {
		if _, _, ok := splitRefresh(bad); ok {
			t.Fatalf("splitRefresh should reject %q", bad)
		}
	}
}

func TestGenerateAnonID_Format(t *testing.T) {
	for i := 0; i < 50; i++ {
		id, err := generateAnonID()
		if err != nil {
			t.Fatal(err)
		}
		if !strings.HasPrefix(id, "নীড়-") {
			t.Fatalf("missing prefix: %q", id)
		}
		digits := strings.TrimPrefix(id, "নীড়-")
		runes := []rune(digits)
		if len(runes) != 5 {
			t.Fatalf("want 5 digits, got %d in %q", len(runes), id)
		}
		for _, r := range runes {
			if r < '০' || r > '৯' {
				t.Fatalf("non-Bengali digit %q in %q", r, id)
			}
		}
	}
}
