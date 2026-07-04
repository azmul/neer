// Package service holds business logic. It depends on store interfaces (not
// GORM) so it is unit-testable, and returns DTOs plus sentinel errors that the
// HTTP layer maps to status codes.
package service

import (
	"context"
	"errors"
	"io"
	"log/slog"
	"regexp"
	"strings"
	"time"

	"neer-backend/internal/auth"
	"neer-backend/internal/config"
	"neer-backend/internal/dto"
	"neer-backend/internal/models"
	"neer-backend/internal/storage"
	"neer-backend/internal/store"
	"neer-backend/internal/video"
)

// Sentinel errors, mapped to HTTP status codes by the transport layer.
var (
	ErrValidation   = errors.New("validation failed")
	ErrInvalidCode  = errors.New("invalid or expired code")
	ErrRateLimited  = errors.New("too many requests")
	ErrNotFound     = store.ErrNotFound
	ErrUnauthorized = errors.New("unauthorized")
)

var phoneRe = regexp.MustCompile(`^\+?[0-9]{6,15}$`)

// Service is the application's business layer.
type Service struct {
	store  store.Store
	tokens *auth.Service
	video  video.Provider
	media  storage.Store
	cfg    config.Config
	log    *slog.Logger
	now    func() time.Time
}

// New builds a Service.
func New(s store.Store, tokens *auth.Service, vp video.Provider, media storage.Store, cfg config.Config, log *slog.Logger) *Service {
	return &Service{store: s, tokens: tokens, video: vp, media: media, cfg: cfg, log: log, now: time.Now}
}

// ── Catalog ───────────────────────────────────────────────────────

func (s *Service) Doctors(ctx context.Context) ([]dto.Doctor, error) {
	rows, err := s.store.Doctors(ctx)
	return mapSlice(rows, dto.FromDoctor), err
}
func (s *Service) Slots(ctx context.Context) ([]dto.TimeSlot, error) {
	rows, err := s.store.Slots(ctx)
	return mapSlice(rows, dto.FromTimeSlot), err
}
func (s *Service) Packages(ctx context.Context) ([]dto.Package, error) {
	rows, err := s.store.Packages(ctx)
	return mapSlice(rows, dto.FromPackage), err
}
func (s *Service) Journey(ctx context.Context) ([]dto.JourneyStep, error) {
	rows, err := s.store.Journey(ctx)
	return mapSlice(rows, dto.FromJourneyStep), err
}
func (s *Service) Articles(ctx context.Context) ([]dto.Article, error) {
	rows, err := s.store.Articles(ctx)
	return mapSlice(rows, dto.FromArticle), err
}
func (s *Service) Article(ctx context.Context, id string) (dto.Article, error) {
	a, err := s.store.Article(ctx, id)
	if err != nil {
		return dto.Article{}, err
	}
	return dto.FromArticle(a), nil
}
func (s *Service) Tests(ctx context.Context) ([]dto.LabTest, error) {
	rows, err := s.store.Tests(ctx)
	return mapSlice(rows, dto.FromLabTest), err
}
func (s *Service) QuizQuestions(ctx context.Context) ([]dto.QuizQuestion, error) {
	rows, err := s.store.QuizQuestions(ctx)
	return mapSlice(rows, dto.FromQuizQuestion), err
}

func (s *Service) Clinics(ctx context.Context) (dto.ClinicsResponse, error) {
	rows, err := s.store.Clinics(ctx)
	if err != nil {
		return dto.ClinicsResponse{}, err
	}
	note, _ := s.store.AppText(ctx, "referral_transparency")
	return dto.ClinicsResponse{Clinics: mapSlice(rows, dto.FromClinic), Transparency: note}, nil
}

// ── Per-user records ──────────────────────────────────────────────

func (s *Service) Reports(ctx context.Context, userID string) (dto.ReportsResponse, error) {
	rows, err := s.store.ReportsByUser(ctx, userID)
	if err != nil {
		return dto.ReportsResponse{}, err
	}
	note, _ := s.store.AppText(ctx, "report_note")
	return dto.ReportsResponse{Files: mapSlice(rows, dto.FromReportFile), Note: note}, nil
}

// UploadReport stores an uploaded file and creates a report record for it.
func (s *Service) UploadReport(ctx context.Context, userID, title, contentType string, r io.Reader) (dto.ReportFile, error) {
	if !storage.Allowed(contentType) {
		return dto.ReportFile{}, ErrValidation
	}
	if strings.TrimSpace(title) == "" {
		title = "আপলোড করা রিপোর্ট"
	}
	id := auth.NewID()
	key := userID + "/" + id + storage.ExtFor(contentType)
	if err := s.media.Save(ctx, key, r); err != nil {
		return dto.ReportFile{}, err
	}
	emoji := "📄"
	if strings.Contains(contentType, "image") {
		emoji = "🖼"
	}
	report := models.ReportFile{
		ID: id, UserID: userID, Title: title, Date: s.today(), Pages: 1,
		Status: "reviewing", Emoji: emoji, ObjectKey: key, ContentType: contentType,
	}
	if err := s.store.CreateReport(ctx, report); err != nil {
		return dto.ReportFile{}, err
	}
	return dto.FromReportFile(report), nil
}

// OpenReportFile returns a reader for a report's uploaded file (caller closes).
func (s *Service) OpenReportFile(ctx context.Context, userID, id string) (io.ReadCloser, string, error) {
	r, err := s.store.ReportByID(ctx, userID, id)
	if err != nil {
		return nil, "", err
	}
	if r.ObjectKey == "" {
		return nil, "", ErrNotFound
	}
	rc, err := s.media.Open(ctx, r.ObjectKey)
	if err != nil {
		return nil, "", err
	}
	return rc, r.ContentType, nil
}

func (s *Service) Prescription(ctx context.Context, userID string) (dto.Prescription, error) {
	p, err := s.store.PrescriptionByUser(ctx, userID)
	if err != nil {
		return dto.Prescription{}, err
	}
	return dto.FromPrescription(p), nil
}

func (s *Service) Profile(ctx context.Context, userID string) (dto.UserProfile, error) {
	p, err := s.store.ProfileByUser(ctx, userID)
	if err != nil {
		return dto.UserProfile{}, err
	}
	return dto.FromUserProfile(p), nil
}

func (s *Service) Chat(ctx context.Context, userID string) (dto.ChatResponse, error) {
	msgs, err := s.store.ChatByUser(ctx, userID)
	if err != nil {
		return dto.ChatResponse{}, err
	}
	replies, err := s.store.ChatReplies(ctx)
	if err != nil {
		return dto.ChatResponse{}, err
	}
	replyTexts := make([]string, len(replies))
	for i, r := range replies {
		replyTexts[i] = r.Text
	}
	name, _ := s.store.AppText(ctx, "coordinator_name")
	status, _ := s.store.AppText(ctx, "coordinator_status")
	return dto.ChatResponse{
		CoordinatorName:   name,
		CoordinatorStatus: status,
		Messages:          mapSlice(msgs, dto.FromChatMessage),
		Replies:           replyTexts,
	}, nil
}

func (s *Service) ChatReply(ctx context.Context, turn int) (dto.ChatReplyResponse, error) {
	replies, err := s.store.ChatReplies(ctx)
	if err != nil {
		return dto.ChatReplyResponse{}, err
	}
	if len(replies) == 0 {
		return dto.ChatReplyResponse{Text: "", Time: "এখন"}, nil
	}
	idx := ((turn % len(replies)) + len(replies)) % len(replies)
	return dto.ChatReplyResponse{Text: replies[idx].Text, Time: "এখন"}, nil
}

// ── Auth ──────────────────────────────────────────────────────────

// RequestOTP validates the phone, enforces a resend cooldown, and stores a
// fresh hashed code. It returns the plaintext code so the transport layer can
// echo it in dev mode.
func (s *Service) RequestOTP(ctx context.Context, phone string) (string, error) {
	phone = strings.TrimSpace(phone)
	if !phoneRe.MatchString(phone) {
		return "", ErrValidation
	}

	if existing, err := s.store.OTP(ctx, phone); err == nil {
		if s.now().Sub(existing.LastSent) < s.cfg.OTPResendEvery {
			return "", ErrRateLimited
		}
	}

	code := auth.NewOTP()
	err := s.store.UpsertOTP(ctx, models.OtpCode{
		Phone:     phone,
		CodeHash:  auth.HashCode(code),
		ExpiresAt: s.now().Add(s.cfg.OTPTTL),
		Attempts:  0,
		LastSent:  s.now(),
	})
	if err != nil {
		return "", err
	}
	s.log.Info("otp issued", "phone", phone) // never log the code
	return code, nil
}

// VerifyOTP checks the code, creates + provisions the user on first login, and
// returns an access token.
func (s *Service) VerifyOTP(ctx context.Context, phone, code string) (dto.AuthResponse, error) {
	phone, code = strings.TrimSpace(phone), strings.TrimSpace(code)
	if phone == "" || code == "" {
		return dto.AuthResponse{}, ErrValidation
	}

	otp, err := s.store.OTP(ctx, phone)
	if err != nil {
		return dto.AuthResponse{}, ErrInvalidCode
	}
	if otp.Attempts >= s.cfg.OTPMaxAttempts {
		return dto.AuthResponse{}, ErrRateLimited
	}
	if s.now().After(otp.ExpiresAt) {
		return dto.AuthResponse{}, ErrInvalidCode
	}
	if !auth.CodeMatches(code, otp.CodeHash) {
		_ = s.store.BumpOTPAttempts(ctx, phone)
		return dto.AuthResponse{}, ErrInvalidCode
	}
	_ = s.store.DeleteOTP(ctx, phone)

	user, err := s.store.UserByPhone(ctx, phone)
	if errors.Is(err, store.ErrNotFound) {
		user = models.User{ID: auth.NewID(), Phone: phone, Role: auth.RolePatient}
		if err := s.store.CreateUser(ctx, user); err != nil {
			return dto.AuthResponse{}, err
		}
		if err := s.store.ProvisionUser(ctx, user.ID); err != nil {
			return dto.AuthResponse{}, err
		}
	} else if err != nil {
		return dto.AuthResponse{}, err
	}
	if user.Role == "" {
		user.Role = auth.RolePatient
	}

	token, err := s.tokens.Generate(user.ID, user.Phone, user.Role)
	if err != nil {
		return dto.AuthResponse{}, err
	}
	return dto.AuthResponse{
		Token: token,
		User:  dto.AuthUser{ID: user.ID, Phone: user.Phone, Role: user.Role},
	}, nil
}

// ── Appointments ──────────────────────────────────────────────────

// BookAppointment validates the chosen doctor + slot and persists a booking.
func (s *Service) BookAppointment(ctx context.Context, userID string, req dto.BookRequest) (dto.Appointment, error) {
	doctors, err := s.store.Doctors(ctx)
	if err != nil {
		return dto.Appointment{}, err
	}
	var docName string
	for _, d := range doctors {
		if d.ID == req.DoctorID {
			docName = d.Name
		}
	}
	if docName == "" {
		return dto.Appointment{}, ErrValidation
	}

	slots, err := s.store.Slots(ctx)
	if err != nil {
		return dto.Appointment{}, err
	}
	var slotLabel string
	var ok bool
	for _, sl := range slots {
		if sl.ID == req.SlotID {
			slotLabel, ok = sl.Label, sl.Available
		}
	}
	if !ok {
		return dto.Appointment{}, ErrValidation // unknown or unavailable slot
	}

	mode := req.Mode
	if mode != "video" {
		mode = "audio"
	}
	a := models.Appointment{
		ID: auth.NewID(), UserID: userID,
		DoctorID: req.DoctorID, DoctorName: docName,
		SlotID: req.SlotID, SlotLabel: slotLabel,
		Mode: mode, Status: "booked", Fee: 600, CreatedAt: s.now(),
	}
	if err := s.store.CreateAppointment(ctx, a); err != nil {
		return dto.Appointment{}, err
	}
	return dto.FromAppointment(a), nil
}

func (s *Service) Appointments(ctx context.Context, userID string) ([]dto.Appointment, error) {
	rows, err := s.store.AppointmentsByUser(ctx, userID)
	return mapSlice(rows, dto.FromAppointment), err
}

func (s *Service) CancelAppointment(ctx context.Context, userID, id string) error {
	return s.store.UpdateAppointmentStatus(ctx, userID, id, "cancelled")
}

// StartCall returns a Daily.co room + meeting token for a booked appointment,
// creating (and persisting) the room on first join.
func (s *Service) StartCall(ctx context.Context, userID, phone, apptID string) (dto.CallSession, error) {
	appt, err := s.store.AppointmentByID(ctx, userID, apptID)
	if err != nil {
		return dto.CallSession{}, err // ErrNotFound → 404
	}
	if appt.Status != "booked" {
		return dto.CallSession{}, ErrValidation
	}

	exp := s.now().Add(2 * time.Hour)
	if appt.RoomName == "" {
		room, err := s.video.CreateRoom(ctx, exp)
		if err != nil {
			return dto.CallSession{}, err
		}
		appt.RoomName, appt.RoomURL = room.Name, room.URL
		if err := s.store.SetAppointmentRoom(ctx, userID, apptID, room.Name, room.URL); err != nil {
			return dto.CallSession{}, err
		}
	}

	token, err := s.video.MeetingToken(ctx, appt.RoomName, phone, exp)
	if err != nil {
		return dto.CallSession{}, err
	}
	return dto.CallSession{RoomURL: appt.RoomURL, Token: token, Live: s.video.Live()}, nil
}

// ── Daily logs ────────────────────────────────────────────────────

func (s *Service) CreateDailyLog(ctx context.Context, userID string, req dto.DailyLogRequest) (dto.DailyLog, error) {
	if strings.TrimSpace(req.Date) == "" {
		return dto.DailyLog{}, ErrValidation
	}
	l := models.DailyLog{
		ID: auth.NewID(), UserID: userID, Date: req.Date,
		Mood: req.Mood, Symptoms: req.Symptoms, Note: req.Note, CreatedAt: s.now(),
	}
	if err := s.store.CreateDailyLog(ctx, l); err != nil {
		return dto.DailyLog{}, err
	}
	return dto.FromDailyLog(l), nil
}

func (s *Service) DailyLogs(ctx context.Context, userID string) ([]dto.DailyLog, error) {
	rows, err := s.store.DailyLogsByUser(ctx, userID)
	return mapSlice(rows, dto.FromDailyLog), err
}

// ── Medications ───────────────────────────────────────────────────

func (s *Service) today() string { return s.now().Format("2006-01-02") }

func (s *Service) Medications(ctx context.Context, userID string) (dto.MedicationsResponse, error) {
	reminders, err := s.store.MedicationRemindersByUser(ctx, userID)
	if err != nil {
		return dto.MedicationsResponse{}, err
	}
	today := s.today()
	items := make([]dto.Medication2, 0, len(reminders))
	totalDue := 0
	for _, r := range reminders {
		taken, _ := s.store.DoseCount(ctx, userID, r.ID, today)
		items = append(items, dto.Medication2{
			ID: r.ID, Name: r.Name, Instructions: r.Instructions,
			Emoji: r.Emoji, Times: r.Times, TakenToday: taken,
		})
		totalDue += len(r.Times)
	}

	// Rolling 7-day adherence.
	from := s.now().AddDate(0, 0, -6).Format("2006-01-02")
	taken7, _ := s.store.DosesSince(ctx, userID, from)
	pct := 0
	if expected := totalDue * 7; expected > 0 {
		pct = taken7 * 100 / expected
		if pct > 100 {
			pct = 100
		}
	}
	return dto.MedicationsResponse{Items: items, AdherencePct: pct}, nil
}

// MarkDoseTaken logs a taken dose for today (capped at the scheduled count).
func (s *Service) MarkDoseTaken(ctx context.Context, userID, reminderID string) (dto.Medication2, error) {
	r, err := s.store.ReminderByID(ctx, userID, reminderID)
	if err != nil {
		return dto.Medication2{}, err // ErrNotFound → 404
	}
	today := s.today()
	taken, _ := s.store.DoseCount(ctx, userID, reminderID, today)
	if taken < len(r.Times) {
		if err := s.store.CreateDose(ctx, models.MedicationDose{
			ID: auth.NewID(), UserID: userID, ReminderID: reminderID,
			Date: today, TakenAt: s.now(),
		}); err != nil {
			return dto.Medication2{}, err
		}
		taken++
	}
	return dto.Medication2{
		ID: r.ID, Name: r.Name, Instructions: r.Instructions,
		Emoji: r.Emoji, Times: r.Times, TakenToday: taken,
	}, nil
}

// ── Today (home aggregate) ────────────────────────────────────────

func (s *Service) Today(ctx context.Context, userID string) (dto.Today, error) {
	today := s.today()

	logs, _ := s.store.DailyLogsByUser(ctx, userID)
	checkedIn := false
	for _, l := range logs {
		if l.Date == today {
			checkedIn = true
			break
		}
	}

	reminders, _ := s.store.MedicationRemindersByUser(ctx, userID)
	due, taken := 0, 0
	for _, r := range reminders {
		due += len(r.Times)
		t, _ := s.store.DoseCount(ctx, userID, r.ID, today)
		if t > len(r.Times) {
			t = len(r.Times)
		}
		taken += t
	}

	appts, _ := s.store.AppointmentsByUser(ctx, userID)
	var next *dto.Appointment
	for _, a := range appts {
		if a.Status == "booked" {
			d := dto.FromAppointment(a)
			next = &d
			break
		}
	}

	hint := ""
	if steps, err := s.store.Journey(ctx); err == nil {
		for _, st := range steps {
			if st.Status == "now" {
				hint = st.Title
				break
			}
		}
	}

	return dto.Today{
		CheckedInToday: checkedIn, MedsDue: due, MedsTaken: taken,
		NextAppointment: next, JourneyHint: hint,
	}, nil
}

func mapSlice[T any, R any](in []T, f func(T) R) []R {
	out := make([]R, len(in))
	for i, v := range in {
		out[i] = f(v)
	}
	return out
}
