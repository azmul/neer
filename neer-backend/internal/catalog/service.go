package catalog

import (
	"context"
	"errors"
)

// ErrNotFound is returned when a single-item lookup misses.
var ErrNotFound = errors.New("not found")

// Service holds catalog business logic. Today it mostly delegates to the
// repository, but it's the seam where caching, filtering, or per-user
// availability rules will live.
type Service struct {
	repo *Repository
}

func NewService(repo *Repository) *Service { return &Service{repo: repo} }

func (s *Service) Doctors(ctx context.Context) ([]Doctor, error)   { return s.repo.Doctors(ctx) }
func (s *Service) Slots(ctx context.Context) ([]TimeSlot, error)   { return s.repo.Slots(ctx) }
func (s *Service) Packages(ctx context.Context) ([]Package, error) { return s.repo.Packages(ctx) }
func (s *Service) Tests(ctx context.Context) ([]LabTest, error)    { return s.repo.Tests(ctx) }
func (s *Service) Clinics(ctx context.Context) ([]Clinic, error)   { return s.repo.Clinics(ctx) }

func (s *Service) Articles(ctx context.Context) ([]Article, error) {
	return s.repo.Articles(ctx, "")
}

// Article returns a single article by id, or ErrNotFound.
func (s *Service) Article(ctx context.Context, id string) (Article, error) {
	list, err := s.repo.Articles(ctx, id)
	if err != nil {
		return Article{}, err
	}
	if len(list) == 0 {
		return Article{}, ErrNotFound
	}
	return list[0], nil
}
