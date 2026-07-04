package catalog

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5"

	"github.com/azmul/neer-backend/internal/db"
)

// Repository reads catalog tables. It depends only on db.Querier, so it can be
// driven by the pool, a transaction, or a fake in tests.
type Repository struct {
	q db.Querier
}

func NewRepository(q db.Querier) *Repository { return &Repository{q: q} }

func (r *Repository) Doctors(ctx context.Context) ([]Doctor, error) {
	rows, err := r.q.Query(ctx, `
		SELECT id, name, specialty, rating, experience_years, bmdc_reg, emoji
		FROM doctors ORDER BY sort_order, id`)
	if err != nil {
		return nil, fmt.Errorf("query doctors: %w", err)
	}
	defer rows.Close()
	var out []Doctor
	for rows.Next() {
		var d Doctor
		if err := rows.Scan(&d.ID, &d.Name, &d.Specialty, &d.Rating, &d.ExperienceYears, &d.BmdcReg, &d.Emoji); err != nil {
			return nil, fmt.Errorf("scan doctor: %w", err)
		}
		out = append(out, d)
	}
	return out, rows.Err()
}

func (r *Repository) Slots(ctx context.Context) ([]TimeSlot, error) {
	rows, err := r.q.Query(ctx, `
		SELECT id, label, available FROM time_slots ORDER BY sort_order, id`)
	if err != nil {
		return nil, fmt.Errorf("query slots: %w", err)
	}
	defer rows.Close()
	var out []TimeSlot
	for rows.Next() {
		var s TimeSlot
		if err := rows.Scan(&s.ID, &s.Label, &s.Available); err != nil {
			return nil, fmt.Errorf("scan slot: %w", err)
		}
		out = append(out, s)
	}
	return out, rows.Err()
}

func (r *Repository) Packages(ctx context.Context) ([]Package, error) {
	rows, err := r.q.Query(ctx, `
		SELECT id, name, price, period, description, features, featured, badge
		FROM packages ORDER BY sort_order, id`)
	if err != nil {
		return nil, fmt.Errorf("query packages: %w", err)
	}
	defer rows.Close()
	var out []Package
	for rows.Next() {
		var p Package
		if err := rows.Scan(&p.ID, &p.Name, &p.Price, &p.Period, &p.Description, &p.Features, &p.Featured, &p.Badge); err != nil {
			return nil, fmt.Errorf("scan package: %w", err)
		}
		out = append(out, p)
	}
	return out, rows.Err()
}

func (r *Repository) Tests(ctx context.Context) ([]LabTest, error) {
	rows, err := r.q.Query(ctx, `
		SELECT id, title, description, price, default_selected
		FROM lab_tests ORDER BY sort_order, id`)
	if err != nil {
		return nil, fmt.Errorf("query tests: %w", err)
	}
	defer rows.Close()
	var out []LabTest
	for rows.Next() {
		var t LabTest
		if err := rows.Scan(&t.ID, &t.Title, &t.Description, &t.Price, &t.DefaultSelected); err != nil {
			return nil, fmt.Errorf("scan test: %w", err)
		}
		out = append(out, t)
	}
	return out, rows.Err()
}

// Clinics loads clinics and their facts in two queries, then assembles them
// in memory (clearer and more testable than a json_agg join).
func (r *Repository) Clinics(ctx context.Context) ([]Clinic, error) {
	rows, err := r.q.Query(ctx, `
		SELECT id, name, location, emoji, verified
		FROM clinics ORDER BY sort_order, id`)
	if err != nil {
		return nil, fmt.Errorf("query clinics: %w", err)
	}
	defer rows.Close()

	clinics := make([]Clinic, 0)
	index := make(map[string]int)
	for rows.Next() {
		var c Clinic
		if err := rows.Scan(&c.ID, &c.Name, &c.Location, &c.Emoji, &c.Verified); err != nil {
			return nil, fmt.Errorf("scan clinic: %w", err)
		}
		c.Facts = []ClinicFact{}
		index[c.ID] = len(clinics)
		clinics = append(clinics, c)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}

	factRows, err := r.q.Query(ctx, `
		SELECT clinic_id, label, value FROM clinic_facts ORDER BY clinic_id, position`)
	if err != nil {
		return nil, fmt.Errorf("query clinic_facts: %w", err)
	}
	defer factRows.Close()
	for factRows.Next() {
		var clinicID string
		var f ClinicFact
		if err := factRows.Scan(&clinicID, &f.Label, &f.Value); err != nil {
			return nil, fmt.Errorf("scan clinic_fact: %w", err)
		}
		if i, ok := index[clinicID]; ok {
			clinics[i].Facts = append(clinics[i].Facts, f)
		}
	}
	return clinics, factRows.Err()
}

// Articles loads every article with its body blocks. `only` optionally filters
// to a single article id (for the detail endpoint).
func (r *Repository) Articles(ctx context.Context, only string) ([]Article, error) {
	var (
		rows pgx.Rows
		err  error
	)
	if only == "" {
		rows, err = r.q.Query(ctx, `
			SELECT id, tag, title, banner_hook, excerpt, gradient_from, gradient_to
			FROM articles ORDER BY sort_order, id`)
	} else {
		rows, err = r.q.Query(ctx, `
			SELECT id, tag, title, banner_hook, excerpt, gradient_from, gradient_to
			FROM articles WHERE id = $1`, only)
	}
	if err != nil {
		return nil, fmt.Errorf("query articles: %w", err)
	}
	defer rows.Close()

	articles := make([]Article, 0)
	index := make(map[string]int)
	for rows.Next() {
		var a Article
		var from, to string
		if err := rows.Scan(&a.ID, &a.Tag, &a.Title, &a.BannerHook, &a.Excerpt, &from, &to); err != nil {
			return nil, fmt.Errorf("scan article: %w", err)
		}
		a.Gradient = []string{from, to}
		a.Blocks = []ArticleBlock{}
		index[a.ID] = len(articles)
		articles = append(articles, a)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}
	if len(articles) == 0 {
		return articles, nil
	}

	// Pull the blocks for the loaded articles.
	ids := make([]string, 0, len(index))
	for id := range index {
		ids = append(ids, id)
	}
	blockRows, err := r.q.Query(ctx, `
		SELECT article_id, kind, text FROM article_blocks
		WHERE article_id = ANY($1) ORDER BY article_id, position`, ids)
	if err != nil {
		return nil, fmt.Errorf("query article_blocks: %w", err)
	}
	defer blockRows.Close()
	for blockRows.Next() {
		var articleID string
		var b ArticleBlock
		if err := blockRows.Scan(&articleID, &b.Kind, &b.Text); err != nil {
			return nil, fmt.Errorf("scan article_block: %w", err)
		}
		if i, ok := index[articleID]; ok {
			articles[i].Blocks = append(articles[i].Blocks, b)
		}
	}
	return articles, blockRows.Err()
}
