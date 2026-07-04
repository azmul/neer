// Package storage abstracts blob storage for uploaded media. A local-disk
// driver is used in dev; the interface lets an S3/GCS driver drop in later.
package storage

import (
	"context"
	"io"
	"os"
	"path/filepath"
	"strings"
)

// Store persists and retrieves opaque objects by key.
type Store interface {
	// Save writes r under key, returning when fully written.
	Save(ctx context.Context, key string, r io.Reader) error
	// Open returns a reader for key (caller closes).
	Open(ctx context.Context, key string) (io.ReadCloser, error)
}

// Local stores objects as files under a base directory.
type Local struct{ base string }

// NewLocal builds a disk-backed store rooted at base.
func NewLocal(base string) *Local { return &Local{base: base} }

func (l *Local) path(key string) string {
	// Keys are "<userID>/<name>"; clean to stay within base.
	clean := filepath.Clean("/" + key) // strips .. traversal
	return filepath.Join(l.base, clean)
}

func (l *Local) Save(_ context.Context, key string, r io.Reader) error {
	p := l.path(key)
	if err := os.MkdirAll(filepath.Dir(p), 0o755); err != nil {
		return err
	}
	f, err := os.Create(p)
	if err != nil {
		return err
	}
	defer f.Close()
	_, err = io.Copy(f, r)
	return err
}

func (l *Local) Open(_ context.Context, key string) (io.ReadCloser, error) {
	return os.Open(l.path(key))
}

// ExtFor maps a content type to a file extension (best-effort).
func ExtFor(contentType string) string {
	switch {
	case strings.Contains(contentType, "pdf"):
		return ".pdf"
	case strings.Contains(contentType, "png"):
		return ".png"
	case strings.Contains(contentType, "jpeg"), strings.Contains(contentType, "jpg"):
		return ".jpg"
	default:
		return ""
	}
}

// Allowed reports whether an uploaded content type is permitted.
func Allowed(contentType string) bool {
	return ExtFor(contentType) != ""
}
