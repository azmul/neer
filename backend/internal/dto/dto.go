// Package dto defines the API wire contract (request/response shapes) and maps
// domain models onto it, so persistence and API can evolve independently.
package dto

import "neer-backend/internal/models"

// ── System / errors ───────────────────────────────────────────────

type HealthResponse struct {
	Status string `json:"status" example:"ok"`
}

// ErrorResponse is the generic client-facing error (no internal details).
type ErrorResponse struct {
	Error     string `json:"error"`
	RequestID string `json:"requestId,omitempty"`
}

// ── Catalog ───────────────────────────────────────────────────────

type Doctor struct {
	ID              string  `json:"id"`
	Name            string  `json:"name"`
	Specialty       string  `json:"specialty"`
	Rating          float64 `json:"rating"`
	ExperienceYears int     `json:"experienceYears"`
	BmdcReg         string  `json:"bmdcReg"`
	Emoji           string  `json:"emoji"`
}

func FromDoctor(m models.Doctor) Doctor {
	return Doctor{m.ID, m.Name, m.Specialty, m.Rating, m.ExperienceYears, m.BmdcReg, m.Emoji}
}

type TimeSlot struct {
	ID        string `json:"id"`
	Label     string `json:"label"`
	Available bool   `json:"available"`
}

func FromTimeSlot(m models.TimeSlot) TimeSlot {
	return TimeSlot{m.ID, m.Label, m.Available}
}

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

func FromPackage(m models.Package) Package {
	return Package{m.ID, m.Name, m.Price, m.Period, m.Description, m.Features, m.Featured, m.Badge}
}

type JourneyStep struct {
	Title       string  `json:"title"`
	Description string  `json:"description"`
	Status      string  `json:"status"`
	Tag         *string `json:"tag"`
	Route       *string `json:"route"`
}

func FromJourneyStep(m models.JourneyStep) JourneyStep {
	return JourneyStep{m.Title, m.Description, m.Status, m.Tag, m.Route}
}

type ArticleBlock struct {
	Text      string `json:"text"`
	IsHeading bool   `json:"isHeading"`
}

type Article struct {
	ID         string         `json:"id"`
	Tag        string         `json:"tag"`
	Title      string         `json:"title"`
	BannerHook string         `json:"bannerHook"`
	Excerpt    string         `json:"excerpt"`
	Gradient   []string       `json:"gradient"`
	Blocks     []ArticleBlock `json:"blocks"`
}

func FromArticle(m models.Article) Article {
	blocks := make([]ArticleBlock, len(m.Blocks))
	for i, b := range m.Blocks {
		blocks[i] = ArticleBlock{b.Text, b.IsHeading}
	}
	return Article{m.ID, m.Tag, m.Title, m.BannerHook, m.Excerpt, m.Gradient, blocks}
}

type LabTest struct {
	ID              string `json:"id"`
	Title           string `json:"title"`
	Description     string `json:"description"`
	Price           int    `json:"price"`
	DefaultSelected bool   `json:"defaultSelected"`
}

func FromLabTest(m models.LabTest) LabTest {
	return LabTest{m.ID, m.Title, m.Description, m.Price, m.DefaultSelected}
}

type ClinicFact struct {
	Label string  `json:"label"`
	Value *string `json:"value"`
}

type Clinic struct {
	ID       string       `json:"id"`
	Name     string       `json:"name"`
	Location string       `json:"location"`
	Facts    []ClinicFact `json:"facts"`
	Verified bool         `json:"verified"`
	Emoji    string       `json:"emoji"`
}

func FromClinic(m models.Clinic) Clinic {
	facts := make([]ClinicFact, len(m.Facts))
	for i, f := range m.Facts {
		facts[i] = ClinicFact{f.Label, f.Value}
	}
	return Clinic{m.ID, m.Name, m.Location, facts, m.Verified, m.Emoji}
}

type QuizQuestion struct {
	Question string   `json:"question"`
	Subtitle string   `json:"subtitle"`
	Reassure string   `json:"reassure"`
	Options  []string `json:"options"`
}

func FromQuizQuestion(m models.QuizQuestion) QuizQuestion {
	return QuizQuestion{m.Question, m.Subtitle, m.Reassure, m.Options}
}

// ── Per-user records ──────────────────────────────────────────────

type ReportFile struct {
	ID      string `json:"id"`
	Title   string `json:"title"`
	Date    string `json:"date"`
	Pages   int    `json:"pages"`
	Status  string `json:"status"`
	Emoji   string `json:"emoji"`
	FileURL string `json:"fileUrl,omitempty"` // relative path to fetch the file, if uploaded
}

func FromReportFile(m models.ReportFile) ReportFile {
	r := ReportFile{
		ID: m.ID, Title: m.Title, Date: m.Date, Pages: m.Pages,
		Status: m.Status, Emoji: m.Emoji,
	}
	if m.ObjectKey != "" {
		r.FileURL = "/reports/" + m.ID + "/file"
	}
	return r
}

type ReportsResponse struct {
	Files []ReportFile `json:"files"`
	Note  string       `json:"note"`
}

type ClinicsResponse struct {
	Clinics      []Clinic `json:"clinics"`
	Transparency string   `json:"transparency"`
}

type Medication struct {
	Name         string `json:"name"`
	Instructions string `json:"instructions"`
	Emoji        string `json:"emoji"`
}

type Prescription struct {
	Title             string       `json:"title"`
	Date              string       `json:"date"`
	ConsultationNo    string       `json:"consultationNo"`
	DoctorName        string       `json:"doctorName"`
	DoctorCredentials string       `json:"doctorCredentials"`
	BmdcReg           string       `json:"bmdcReg"`
	Medications       []Medication `json:"medications"`
	Signature         string       `json:"signature"`
	NextCall          string       `json:"nextCall"`
}

func FromPrescription(m models.Prescription) Prescription {
	meds := make([]Medication, len(m.Medications))
	for i, md := range m.Medications {
		meds[i] = Medication{md.Name, md.Instructions, md.Emoji}
	}
	return Prescription{m.Title, m.Date, m.ConsultationNo, m.DoctorName,
		m.DoctorCredentials, m.BmdcReg, meds, m.Signature, m.NextCall}
}

type UserProfile struct {
	AnonID        string `json:"anonId"`
	GreetingName  string `json:"greetingName"`
	ActivePackage string `json:"activePackage"`
	DaysLeft      int    `json:"daysLeft"`
	PackagePrice  string `json:"packagePrice"`
	InviteCode    string `json:"inviteCode"`
}

func FromUserProfile(m models.UserProfile) UserProfile {
	return UserProfile{m.AnonID, m.GreetingName, m.ActivePackage, m.DaysLeft,
		m.PackagePrice, m.InviteCode}
}

type ChatMessage struct {
	ID     string `json:"id"`
	Text   string `json:"text"`
	Time   string `json:"time"`
	FromMe bool   `json:"fromMe"`
}

func FromChatMessage(m models.ChatMessage) ChatMessage {
	return ChatMessage{m.ID, m.Text, m.Time, m.FromMe}
}

type ChatResponse struct {
	CoordinatorName   string        `json:"coordinatorName"`
	CoordinatorStatus string        `json:"coordinatorStatus"`
	Messages          []ChatMessage `json:"messages"`
	Replies           []string      `json:"replies"`
}

type ChatReplyRequest struct {
	Text string `json:"text" example:"ঠিক আছে"`
	Turn int    `json:"turn" example:"0"`
}

type ChatReplyResponse struct {
	Text string `json:"text"`
	Time string `json:"time" example:"এখন"`
}

// ── Auth ──────────────────────────────────────────────────────────

type OTPRequest struct {
	Phone string `json:"phone" example:"+8801700000000"`
}

type OTPResponse struct {
	Message string `json:"message" example:"OTP sent"`
	DevCode string `json:"devCode,omitempty"`
}

type VerifyRequest struct {
	Phone string `json:"phone" example:"+8801700000000"`
	Code  string `json:"code" example:"123456"`
}

type AuthUser struct {
	ID    string `json:"id"`
	Phone string `json:"phone"`
	Role  string `json:"role"`
}

type AuthResponse struct {
	Token string   `json:"token"`
	User  AuthUser `json:"user"`
}

// ── Appointments ──────────────────────────────────────────────────

type Appointment struct {
	ID         string `json:"id"`
	DoctorID   string `json:"doctorId"`
	DoctorName string `json:"doctorName"`
	SlotID     string `json:"slotId"`
	SlotLabel  string `json:"slotLabel"`
	Mode       string `json:"mode"`
	Status     string `json:"status"`
	Fee        int    `json:"fee"`
}

func FromAppointment(m models.Appointment) Appointment {
	return Appointment{m.ID, m.DoctorID, m.DoctorName, m.SlotID, m.SlotLabel,
		m.Mode, m.Status, m.Fee}
}

// BookRequest is the body for POST /appointments.
type BookRequest struct {
	DoctorID string `json:"doctorId" example:"farhana"`
	SlotID   string `json:"slotId" example:"s3"`
	Mode     string `json:"mode" example:"audio"`
}

// CallSession is the Daily.co room + meeting token for joining a consult.
// `live` is false in dev-stub mode (no real call without a Daily API key).
type CallSession struct {
	RoomURL string `json:"roomUrl"`
	Token   string `json:"token"`
	Live    bool   `json:"live"`
}

// ── Daily logs ────────────────────────────────────────────────────

type DailyLog struct {
	ID       string   `json:"id"`
	Date     string   `json:"date"`
	Mood     string   `json:"mood"`
	Symptoms []string `json:"symptoms"`
	Note     string   `json:"note"`
}

func FromDailyLog(m models.DailyLog) DailyLog {
	return DailyLog{m.ID, m.Date, m.Mood, m.Symptoms, m.Note}
}

// DailyLogRequest is the body for POST /logs.
type DailyLogRequest struct {
	Date     string   `json:"date" example:"2026-07-02"`
	Mood     string   `json:"mood" example:"hopeful"`
	Symptoms []string `json:"symptoms"`
	Note     string   `json:"note"`
}

// ── Medications ───────────────────────────────────────────────────

type Medication2 struct { // "Medication" name is taken by the prescription line
	ID           string   `json:"id"`
	Name         string   `json:"name"`
	Instructions string   `json:"instructions"`
	Emoji        string   `json:"emoji"`
	Times        []string `json:"times"`
	TakenToday   int      `json:"takenToday"`
}

// MedicationsResponse is the medications list plus a rolling adherence %.
type MedicationsResponse struct {
	Items        []Medication2 `json:"items"`
	AdherencePct int           `json:"adherencePct"` // last 7 days, 0..100
}

// ── Today (home aggregate) ────────────────────────────────────────

type Today struct {
	CheckedInToday  bool         `json:"checkedInToday"`
	MedsDue         int          `json:"medsDue"`
	MedsTaken       int          `json:"medsTaken"`
	NextAppointment *Appointment `json:"nextAppointment"`
	JourneyHint     string       `json:"journeyHint"`
}
