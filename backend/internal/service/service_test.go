package service

import (
	"context"
	"errors"
	"io"
	"log/slog"
	"os"
	"testing"
	"time"

	"neer-backend/internal/auth"
	"neer-backend/internal/config"
	"neer-backend/internal/models"
	"neer-backend/internal/storage"
	"neer-backend/internal/store"
	"neer-backend/internal/video"
)

// fakeStore is an in-memory store.Store for auth-flow tests. Catalog/record
// reads are unused here and return zero values.
type fakeStore struct {
	otps        map[string]models.OtpCode
	users       map[string]models.User // by phone
	provisioned []string
}

func newFakeStore() *fakeStore {
	return &fakeStore{otps: map[string]models.OtpCode{}, users: map[string]models.User{}}
}

// Users / OTP
func (f *fakeStore) OTP(_ context.Context, phone string) (models.OtpCode, error) {
	o, ok := f.otps[phone]
	if !ok {
		return models.OtpCode{}, store.ErrNotFound
	}
	return o, nil
}
func (f *fakeStore) UpsertOTP(_ context.Context, o models.OtpCode) error {
	f.otps[o.Phone] = o
	return nil
}
func (f *fakeStore) DeleteOTP(_ context.Context, phone string) error {
	delete(f.otps, phone)
	return nil
}
func (f *fakeStore) BumpOTPAttempts(_ context.Context, phone string) error {
	o := f.otps[phone]
	o.Attempts++
	f.otps[phone] = o
	return nil
}
func (f *fakeStore) UserByPhone(_ context.Context, phone string) (models.User, error) {
	u, ok := f.users[phone]
	if !ok {
		return models.User{}, store.ErrNotFound
	}
	return u, nil
}
func (f *fakeStore) CreateUser(_ context.Context, u models.User) error {
	f.users[u.Phone] = u
	return nil
}
func (f *fakeStore) ProvisionUser(_ context.Context, userID string) error {
	f.provisioned = append(f.provisioned, userID)
	return nil
}

// Unused catalog/record reads.
func (f *fakeStore) Doctors(context.Context) ([]models.Doctor, error)      { return nil, nil }
func (f *fakeStore) Slots(context.Context) ([]models.TimeSlot, error)      { return nil, nil }
func (f *fakeStore) Packages(context.Context) ([]models.Package, error)    { return nil, nil }
func (f *fakeStore) Journey(context.Context) ([]models.JourneyStep, error) { return nil, nil }
func (f *fakeStore) Articles(context.Context) ([]models.Article, error)    { return nil, nil }
func (f *fakeStore) Article(context.Context, string) (models.Article, error) {
	return models.Article{}, nil
}
func (f *fakeStore) Tests(context.Context) ([]models.LabTest, error)  { return nil, nil }
func (f *fakeStore) Clinics(context.Context) ([]models.Clinic, error) { return nil, nil }
func (f *fakeStore) QuizQuestions(context.Context) ([]models.QuizQuestion, error) {
	return nil, nil
}
func (f *fakeStore) ChatReplies(context.Context) ([]models.ChatReply, error) { return nil, nil }
func (f *fakeStore) AppText(context.Context, string) (string, error)         { return "", nil }
func (f *fakeStore) ReportsByUser(context.Context, string) ([]models.ReportFile, error) {
	return nil, nil
}
func (f *fakeStore) ReportByID(context.Context, string, string) (models.ReportFile, error) {
	return models.ReportFile{}, nil
}
func (f *fakeStore) CreateReport(context.Context, models.ReportFile) error { return nil }
func (f *fakeStore) PrescriptionByUser(context.Context, string) (models.Prescription, error) {
	return models.Prescription{}, nil
}
func (f *fakeStore) ProfileByUser(context.Context, string) (models.UserProfile, error) {
	return models.UserProfile{}, nil
}
func (f *fakeStore) ChatByUser(context.Context, string) ([]models.ChatMessage, error) {
	return nil, nil
}
func (f *fakeStore) CreateAppointment(context.Context, models.Appointment) error { return nil }
func (f *fakeStore) AppointmentsByUser(context.Context, string) ([]models.Appointment, error) {
	return nil, nil
}
func (f *fakeStore) AppointmentByID(context.Context, string, string) (models.Appointment, error) {
	return models.Appointment{}, nil
}
func (f *fakeStore) UpdateAppointmentStatus(context.Context, string, string, string) error {
	return nil
}
func (f *fakeStore) SetAppointmentRoom(context.Context, string, string, string, string) error {
	return nil
}
func (f *fakeStore) CreateDailyLog(context.Context, models.DailyLog) error { return nil }
func (f *fakeStore) DailyLogsByUser(context.Context, string) ([]models.DailyLog, error) {
	return nil, nil
}
func (f *fakeStore) MedicationRemindersByUser(context.Context, string) ([]models.MedicationReminder, error) {
	return nil, nil
}
func (f *fakeStore) ReminderByID(context.Context, string, string) (models.MedicationReminder, error) {
	return models.MedicationReminder{}, nil
}
func (f *fakeStore) CreateDose(context.Context, models.MedicationDose) error { return nil }
func (f *fakeStore) DoseCount(context.Context, string, string, string) (int, error) {
	return 0, nil
}
func (f *fakeStore) DosesSince(context.Context, string, string) (int, error) { return 0, nil }
func (f *fakeStore) DeleteExpiredOTPs(context.Context, time.Time) (int64, error) {
	return 0, nil
}

func testService(fs *fakeStore, clock time.Time) *Service {
	cfg := config.Config{
		AppEnv: "development", TokenTTL: time.Hour, OTPTTL: 5 * time.Minute,
		OTPMaxAttempts: 5, OTPResendEvery: 60 * time.Second,
	}
	svc := New(fs, auth.NewService("test-secret", time.Hour), video.NewStub("https://x.daily.co"),
		storage.NewLocal(os.TempDir()), cfg, slog.New(slog.NewTextHandler(io.Discard, nil)))
	svc.now = func() time.Time { return clock }
	return svc
}

func TestRequestOTP_Validation(t *testing.T) {
	svc := testService(newFakeStore(), time.Unix(1_700_000_000, 0))
	if _, err := svc.RequestOTP(context.Background(), "not-a-phone"); !errors.Is(err, ErrValidation) {
		t.Fatalf("want ErrValidation, got %v", err)
	}
}

func TestRequestOTP_ResendCooldown(t *testing.T) {
	fs := newFakeStore()
	svc := testService(fs, time.Unix(1_700_000_000, 0))
	if _, err := svc.RequestOTP(context.Background(), "+8801700000000"); err != nil {
		t.Fatalf("first request: %v", err)
	}
	if _, err := svc.RequestOTP(context.Background(), "+8801700000000"); !errors.Is(err, ErrRateLimited) {
		t.Fatalf("want ErrRateLimited on immediate resend, got %v", err)
	}
}

func TestVerifyOTP_SuccessCreatesAndProvisionsUser(t *testing.T) {
	fs := newFakeStore()
	clock := time.Unix(1_700_000_000, 0)
	svc := testService(fs, clock)

	code, err := svc.RequestOTP(context.Background(), "+8801700000000")
	if err != nil {
		t.Fatalf("request: %v", err)
	}
	resp, err := svc.VerifyOTP(context.Background(), "+8801700000000", code)
	if err != nil {
		t.Fatalf("verify: %v", err)
	}
	if resp.Token == "" || resp.User.Phone != "+8801700000000" {
		t.Fatalf("bad auth response: %+v", resp)
	}
	if len(fs.provisioned) != 1 {
		t.Fatalf("expected user provisioned once, got %d", len(fs.provisioned))
	}
	if _, ok := fs.otps["+8801700000000"]; ok {
		t.Fatal("expected OTP consumed after success")
	}
}

func TestVerifyOTP_WrongCodeBumpsAttempts(t *testing.T) {
	fs := newFakeStore()
	svc := testService(fs, time.Unix(1_700_000_000, 0))
	if _, err := svc.RequestOTP(context.Background(), "+8801700000000"); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.VerifyOTP(context.Background(), "+8801700000000", "000000"); !errors.Is(err, ErrInvalidCode) {
		t.Fatalf("want ErrInvalidCode, got %v", err)
	}
	if fs.otps["+8801700000000"].Attempts != 1 {
		t.Fatalf("expected attempts bumped to 1, got %d", fs.otps["+8801700000000"].Attempts)
	}
}

func TestVerifyOTP_Expired(t *testing.T) {
	fs := newFakeStore()
	clock := time.Unix(1_700_000_000, 0)
	svc := testService(fs, clock)
	code, _ := svc.RequestOTP(context.Background(), "+8801700000000")

	svc.now = func() time.Time { return clock.Add(10 * time.Minute) } // past TTL
	if _, err := svc.VerifyOTP(context.Background(), "+8801700000000", code); !errors.Is(err, ErrInvalidCode) {
		t.Fatalf("want ErrInvalidCode for expired, got %v", err)
	}
}

func TestVerifyOTP_TooManyAttempts(t *testing.T) {
	fs := newFakeStore()
	svc := testService(fs, time.Unix(1_700_000_000, 0))
	code, _ := svc.RequestOTP(context.Background(), "+8801700000000")
	o := fs.otps["+8801700000000"]
	o.Attempts = 5
	fs.otps["+8801700000000"] = o
	if _, err := svc.VerifyOTP(context.Background(), "+8801700000000", code); !errors.Is(err, ErrRateLimited) {
		t.Fatalf("want ErrRateLimited when locked out, got %v", err)
	}
}
