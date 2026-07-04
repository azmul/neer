// Package video abstracts the video-call provider. The Daily.co implementation
// creates rooms and mints meeting tokens via Daily's REST API; a dev stub is
// used when no API key is configured.
package video

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"strings"
	"time"
)

// Room is a created video room.
type Room struct {
	Name string
	URL  string
}

// Provider creates rooms and issues per-user meeting tokens.
type Provider interface {
	// Live reports whether a real provider is configured (vs the dev stub).
	Live() bool
	CreateRoom(ctx context.Context, exp time.Time) (Room, error)
	MeetingToken(ctx context.Context, roomName, userName string, exp time.Time) (string, error)
}

// ── Daily.co ──────────────────────────────────────────────────────

const dailyBase = "https://api.daily.co/v1"

// Daily talks to the Daily.co REST API.
type Daily struct {
	apiKey string
	client *http.Client
}

// NewDaily builds a Daily provider.
func NewDaily(apiKey string) *Daily {
	return &Daily{apiKey: apiKey, client: &http.Client{Timeout: 10 * time.Second}}
}

func (d *Daily) Live() bool { return true }

func (d *Daily) do(ctx context.Context, path string, body any, out any) error {
	buf, _ := json.Marshal(body)
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, dailyBase+path, bytes.NewReader(buf))
	if err != nil {
		return err
	}
	req.Header.Set("Authorization", "Bearer "+d.apiKey)
	req.Header.Set("Content-Type", "application/json")

	res, err := d.client.Do(req)
	if err != nil {
		return err
	}
	defer res.Body.Close()
	if res.StatusCode >= 300 {
		return fmt.Errorf("daily: %s returned %d", path, res.StatusCode)
	}
	return json.NewDecoder(res.Body).Decode(out)
}

func (d *Daily) CreateRoom(ctx context.Context, exp time.Time) (Room, error) {
	var out struct {
		Name string `json:"name"`
		URL  string `json:"url"`
	}
	body := map[string]any{
		"privacy": "private",
		"properties": map[string]any{
			"exp":               exp.Unix(),
			"enable_prejoin_ui": true,
			"enable_chat":       true,
		},
	}
	if err := d.do(ctx, "/rooms", body, &out); err != nil {
		return Room{}, err
	}
	return Room{Name: out.Name, URL: out.URL}, nil
}

func (d *Daily) MeetingToken(ctx context.Context, roomName, userName string, exp time.Time) (string, error) {
	var out struct {
		Token string `json:"token"`
	}
	body := map[string]any{
		"properties": map[string]any{
			"room_name": roomName,
			"user_name": userName,
			"exp":       exp.Unix(),
		},
	}
	if err := d.do(ctx, "/meeting-tokens", body, &out); err != nil {
		return "", err
	}
	return out.Token, nil
}

// ── Dev stub ──────────────────────────────────────────────────────

// Stub returns a deterministic room URL and empty token so the app + flow can
// be exercised without a Daily API key. Real calls require a live provider.
type Stub struct{ domain string }

// NewStub builds a stub whose URLs live under domain (e.g. https://x.daily.co).
func NewStub(domain string) *Stub {
	return &Stub{domain: strings.TrimRight(domain, "/")}
}

func (s *Stub) Live() bool { return false }

func (s *Stub) CreateRoom(_ context.Context, _ time.Time) (Room, error) {
	name := "neer-dev"
	return Room{Name: name, URL: s.domain + "/" + name}, nil
}

func (s *Stub) MeetingToken(_ context.Context, _, _ string, _ time.Time) (string, error) {
	return "", nil // no token in stub mode
}

// New picks the real provider when an API key is set, else the stub.
func New(apiKey, domain string) Provider {
	if apiKey != "" {
		return NewDaily(apiKey)
	}
	return NewStub(domain)
}
