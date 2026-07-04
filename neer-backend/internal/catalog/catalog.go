// Package catalog serves the read-only reference data the app consumes:
// doctors, time slots, packages, lab tests, clinics and learn-library articles.
//
// Layering: handler → service → repository. The repository owns SQL, the
// service owns assembly/business rules, the handler owns HTTP.
package catalog

// Doctor is a BMDC-registered specialist. JSON mirrors the Flutter `Doctor` model.
type Doctor struct {
	ID              string  `json:"id"`
	Name            string  `json:"name"`
	Specialty       string  `json:"specialty"`
	Rating          float64 `json:"rating"`
	ExperienceYears int     `json:"experienceYears"`
	BmdcReg         string  `json:"bmdcReg"`
	Emoji           string  `json:"emoji"`
}

// TimeSlot is a bookable consultation slot.
type TimeSlot struct {
	ID        string `json:"id"`
	Label     string `json:"label"`
	Available bool   `json:"available"`
}

// Package is a subscription tier.
type Package struct {
	ID          string   `json:"id"`
	Name        string   `json:"name"`
	Price       int      `json:"price"`
	Period      string   `json:"period"`
	Description string   `json:"description"`
	Features    []string `json:"features"`
	Featured    bool     `json:"featured"`
	Badge       *string  `json:"badge"`
}

// LabTest is a doctor-recommended diagnostic test.
type LabTest struct {
	ID              string `json:"id"`
	Title           string `json:"title"`
	Description     string `json:"description"`
	Price           int    `json:"price"`
	DefaultSelected bool   `json:"defaultSelected"`
}

// ClinicFact is a short chip on a clinic card; Value may be nil.
type ClinicFact struct {
	Label string  `json:"label"`
	Value *string `json:"value"`
}

// Clinic is a নীড়-verified referral clinic.
type Clinic struct {
	ID       string       `json:"id"`
	Name     string       `json:"name"`
	Location string       `json:"location"`
	Emoji    string       `json:"emoji"`
	Verified bool         `json:"verified"`
	Facts    []ClinicFact `json:"facts"`
}

// ArticleBlock is one content block of an article body.
type ArticleBlock struct {
	Kind string `json:"kind"` // "heading" | "paragraph"
	Text string `json:"text"`
}

// Article is a learn-library entry. `Gradient` is [from, to] hex strings, to
// match the Flutter `Article.gradient` (List<Color>). Blocks carry the body.
type Article struct {
	ID         string         `json:"id"`
	Tag        string         `json:"tag"`
	Title      string         `json:"title"`
	BannerHook string         `json:"bannerHook"`
	Excerpt    string         `json:"excerpt"`
	Gradient   []string       `json:"gradient"`
	Blocks     []ArticleBlock `json:"blocks"`
}
