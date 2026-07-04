// Package models defines the GORM-backed database entities.
//
// These are persistence types only. The API wire contract lives in package
// dto, so storage and API can evolve independently.
package models

import "time"

// User is an authenticated account, identified by phone number.
type User struct {
	ID        string `gorm:"primaryKey"`
	Phone     string `gorm:"uniqueIndex"`
	Role      string `gorm:"default:patient"` // patient | doctor | admin
	CreatedAt time.Time
}

// OtpCode is the active one-time code for a phone (one row per phone; upserted
// on each request). The code is stored hashed, with an attempt counter and
// last-sent timestamp for anti-abuse.
type OtpCode struct {
	Phone     string `gorm:"primaryKey"`
	CodeHash  string
	ExpiresAt time.Time
	Attempts  int
	LastSent  time.Time
}

// ── Catalog (global, shared) ──────────────────────────────────────

type Doctor struct {
	ID              string `gorm:"primaryKey"`
	Name            string
	Specialty       string
	Rating          float64
	ExperienceYears int
	BmdcReg         string
	Emoji           string
	SortOrder       int `gorm:"column:sort_order"`
}

type TimeSlot struct {
	ID        string `gorm:"primaryKey"`
	Label     string
	Available bool
	SortOrder int `gorm:"column:sort_order"`
}

type Package struct {
	ID          string `gorm:"primaryKey"`
	Name        string
	Price       int
	Period      string
	Description string
	Features    []string `gorm:"serializer:json"`
	Featured    bool
	Badge       *string
	SortOrder   int `gorm:"column:sort_order"`
}

type JourneyStep struct {
	ID          string `gorm:"primaryKey"`
	Title       string
	Description string
	Status      string
	Tag         *string
	Route       *string
	SortOrder   int `gorm:"column:sort_order"`
}

type ArticleBlock struct {
	Text      string `json:"text"`
	IsHeading bool   `json:"isHeading"`
}

type Article struct {
	ID         string `gorm:"primaryKey"`
	Tag        string
	Title      string
	BannerHook string
	Excerpt    string
	Gradient   []string       `gorm:"serializer:json"`
	Blocks     []ArticleBlock `gorm:"serializer:json"`
	SortOrder  int            `gorm:"column:sort_order"`
}

type LabTest struct {
	ID              string `gorm:"primaryKey"`
	Title           string
	Description     string
	Price           int
	DefaultSelected bool
	SortOrder       int `gorm:"column:sort_order"`
}

type ClinicFact struct {
	Label string  `json:"label"`
	Value *string `json:"value"`
}

type Clinic struct {
	ID        string `gorm:"primaryKey"`
	Name      string
	Location  string
	Facts     []ClinicFact `gorm:"serializer:json"`
	Verified  bool
	Emoji     string
	SortOrder int `gorm:"column:sort_order"`
}

type QuizQuestion struct {
	ID        int `gorm:"primaryKey"`
	Question  string
	Subtitle  string
	Reassure  string
	Options   []string `gorm:"serializer:json"`
	SortOrder int      `gorm:"column:sort_order"`
}

type ChatReply struct {
	ID        int `gorm:"primaryKey"`
	Text      string
	SortOrder int `gorm:"column:sort_order"`
}

// AppText is a key/value store for global config strings.
type AppText struct {
	Key   string `gorm:"primaryKey"`
	Value string
}

// ── Per-user records ──────────────────────────────────────────────

type ReportFile struct {
	ID          string `gorm:"primaryKey"`
	UserID      string `gorm:"index"`
	Title       string
	Date        string
	Pages       int
	Status      string
	Emoji       string
	ObjectKey   string // storage key when a file was uploaded (else empty)
	ContentType string
	SortOrder   int `gorm:"column:sort_order"`
}

type Medication struct {
	Name         string `json:"name"`
	Instructions string `json:"instructions"`
	Emoji        string `json:"emoji"`
}

type Prescription struct {
	ID                string `gorm:"primaryKey"`
	UserID            string `gorm:"uniqueIndex"`
	Title             string
	Date              string
	ConsultationNo    string
	DoctorName        string
	DoctorCredentials string
	BmdcReg           string
	Medications       []Medication `gorm:"serializer:json"`
	Signature         string
	NextCall          string
}

type UserProfile struct {
	ID            string `gorm:"primaryKey"`
	UserID        string `gorm:"uniqueIndex"`
	AnonID        string
	GreetingName  string
	ActivePackage string
	DaysLeft      int
	PackagePrice  string
	InviteCode    string
}

type ChatMessage struct {
	ID        string `gorm:"primaryKey"`
	UserID    string `gorm:"index"`
	Text      string
	Time      string
	FromMe    bool
	SortOrder int `gorm:"column:sort_order"`
}

// Appointment is a persisted consultation booking (real booking, replacing the
// static slot picker). Status: booked | cancelled | completed.
type Appointment struct {
	ID         string `gorm:"primaryKey"`
	UserID     string `gorm:"index"`
	DoctorID   string
	DoctorName string
	SlotID     string
	SlotLabel  string
	Mode       string // audio | video
	Status     string // booked | cancelled | completed
	Fee        int
	RoomName   string // Daily.co room (set on first call)
	RoomURL    string
	CreatedAt  time.Time
}

// MedicationReminder is a per-user medication schedule, provisioned from the
// prescription. `Times` are clock strings like "08:00".
type MedicationReminder struct {
	ID           string `gorm:"primaryKey"`
	UserID       string `gorm:"index"`
	Name         string
	Instructions string
	Emoji        string
	Times        []string `gorm:"serializer:json"`
	Active       bool
	SortOrder    int `gorm:"column:sort_order"`
}

// MedicationDose logs a taken dose (adherence tracking).
type MedicationDose struct {
	ID         string `gorm:"primaryKey"`
	UserID     string `gorm:"index"`
	ReminderID string `gorm:"index"`
	Date       string `gorm:"index"` // YYYY-MM-DD
	TakenAt    time.Time
}

// DailyLog is a per-user daily symptom/mood check-in.
type DailyLog struct {
	ID        string   `gorm:"primaryKey"`
	UserID    string   `gorm:"index"`
	Date      string   `gorm:"index"` // YYYY-MM-DD
	Mood      string   // e.g. "calm" | "anxious" | "hopeful" | "low"
	Symptoms  []string `gorm:"serializer:json"`
	Note      string
	CreatedAt time.Time
}
