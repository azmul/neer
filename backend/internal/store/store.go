// Package store is the data-access layer: repository interfaces plus a GORM
// implementation. Services depend on the interfaces, so business logic is
// testable without a live database.
package store

import (
	"context"
	"errors"
	"time"

	"gorm.io/gorm"

	"neer-backend/internal/models"
)

// ErrNotFound is returned when a lookup finds no row.
var ErrNotFound = errors.New("store: not found")

// Catalog reads global, shared content.
type Catalog interface {
	Doctors(ctx context.Context) ([]models.Doctor, error)
	Slots(ctx context.Context) ([]models.TimeSlot, error)
	Packages(ctx context.Context) ([]models.Package, error)
	Journey(ctx context.Context) ([]models.JourneyStep, error)
	Articles(ctx context.Context) ([]models.Article, error)
	Article(ctx context.Context, id string) (models.Article, error)
	Tests(ctx context.Context) ([]models.LabTest, error)
	Clinics(ctx context.Context) ([]models.Clinic, error)
	QuizQuestions(ctx context.Context) ([]models.QuizQuestion, error)
	ChatReplies(ctx context.Context) ([]models.ChatReply, error)
	AppText(ctx context.Context, key string) (string, error)
}

// Records reads per-user data.
type Records interface {
	ReportsByUser(ctx context.Context, userID string) ([]models.ReportFile, error)
	ReportByID(ctx context.Context, userID, id string) (models.ReportFile, error)
	CreateReport(ctx context.Context, r models.ReportFile) error
	PrescriptionByUser(ctx context.Context, userID string) (models.Prescription, error)
	ProfileByUser(ctx context.Context, userID string) (models.UserProfile, error)
	ChatByUser(ctx context.Context, userID string) ([]models.ChatMessage, error)

	// Appointments
	CreateAppointment(ctx context.Context, a models.Appointment) error
	AppointmentsByUser(ctx context.Context, userID string) ([]models.Appointment, error)
	AppointmentByID(ctx context.Context, userID, id string) (models.Appointment, error)
	UpdateAppointmentStatus(ctx context.Context, userID, id, status string) error
	SetAppointmentRoom(ctx context.Context, userID, id, roomName, roomURL string) error

	// Daily logs
	CreateDailyLog(ctx context.Context, l models.DailyLog) error
	DailyLogsByUser(ctx context.Context, userID string) ([]models.DailyLog, error)

	// Medications
	MedicationRemindersByUser(ctx context.Context, userID string) ([]models.MedicationReminder, error)
	ReminderByID(ctx context.Context, userID, id string) (models.MedicationReminder, error)
	CreateDose(ctx context.Context, d models.MedicationDose) error
	DoseCount(ctx context.Context, userID, reminderID, date string) (int, error)
	DosesSince(ctx context.Context, userID, dateFrom string) (int, error)
}

// Users handles accounts, OTP lifecycle, and per-user provisioning.
type Users interface {
	UserByPhone(ctx context.Context, phone string) (models.User, error)
	CreateUser(ctx context.Context, u models.User) error
	UpsertOTP(ctx context.Context, o models.OtpCode) error
	OTP(ctx context.Context, phone string) (models.OtpCode, error)
	DeleteOTP(ctx context.Context, phone string) error
	BumpOTPAttempts(ctx context.Context, phone string) error
	DeleteExpiredOTPs(ctx context.Context, now time.Time) (int64, error)
	// ProvisionUser creates the per-user records (profile, reports,
	// prescription, chat thread, medication reminders) for a newly registered
	// user, in one tx.
	ProvisionUser(ctx context.Context, userID string) error
}

// Store aggregates every repository.
type Store interface {
	Catalog
	Records
	Users
}

// GORM implements Store on top of a *gorm.DB.
type GORM struct{ db *gorm.DB }

// New builds a GORM-backed store.
func New(db *gorm.DB) *GORM { return &GORM{db: db} }

func (g *GORM) findOrdered(ctx context.Context, dst any) error {
	return g.db.WithContext(ctx).Order("sort_order").Find(dst).Error
}

func (g *GORM) Doctors(ctx context.Context) (r []models.Doctor, err error) {
	return r, g.findOrdered(ctx, &r)
}
func (g *GORM) Slots(ctx context.Context) (r []models.TimeSlot, err error) {
	return r, g.findOrdered(ctx, &r)
}
func (g *GORM) Packages(ctx context.Context) (r []models.Package, err error) {
	return r, g.findOrdered(ctx, &r)
}
func (g *GORM) Journey(ctx context.Context) (r []models.JourneyStep, err error) {
	return r, g.findOrdered(ctx, &r)
}
func (g *GORM) Articles(ctx context.Context) (r []models.Article, err error) {
	return r, g.findOrdered(ctx, &r)
}
func (g *GORM) Tests(ctx context.Context) (r []models.LabTest, err error) {
	return r, g.findOrdered(ctx, &r)
}
func (g *GORM) Clinics(ctx context.Context) (r []models.Clinic, err error) {
	return r, g.findOrdered(ctx, &r)
}
func (g *GORM) QuizQuestions(ctx context.Context) (r []models.QuizQuestion, err error) {
	return r, g.findOrdered(ctx, &r)
}
func (g *GORM) ChatReplies(ctx context.Context) (r []models.ChatReply, err error) {
	return r, g.findOrdered(ctx, &r)
}

func (g *GORM) Article(ctx context.Context, id string) (models.Article, error) {
	var a models.Article
	err := g.db.WithContext(ctx).First(&a, "id = ?", id).Error
	return a, mapErr(err)
}

func (g *GORM) AppText(ctx context.Context, key string) (string, error) {
	var t models.AppText
	if err := g.db.WithContext(ctx).First(&t, "key = ?", key).Error; err != nil {
		return "", mapErr(err)
	}
	return t.Value, nil
}

func (g *GORM) ReportsByUser(ctx context.Context, userID string) (r []models.ReportFile, err error) {
	return r, g.db.WithContext(ctx).Where("user_id = ?", userID).Order("sort_order").Find(&r).Error
}

func (g *GORM) ReportByID(ctx context.Context, userID, id string) (models.ReportFile, error) {
	var r models.ReportFile
	err := g.db.WithContext(ctx).First(&r, "id = ? AND user_id = ?", id, userID).Error
	return r, mapErr(err)
}

func (g *GORM) CreateReport(ctx context.Context, r models.ReportFile) error {
	return g.db.WithContext(ctx).Create(&r).Error
}

func (g *GORM) PrescriptionByUser(ctx context.Context, userID string) (models.Prescription, error) {
	var p models.Prescription
	err := g.db.WithContext(ctx).First(&p, "user_id = ?", userID).Error
	return p, mapErr(err)
}

func (g *GORM) ProfileByUser(ctx context.Context, userID string) (models.UserProfile, error) {
	var p models.UserProfile
	err := g.db.WithContext(ctx).First(&p, "user_id = ?", userID).Error
	return p, mapErr(err)
}

func (g *GORM) ChatByUser(ctx context.Context, userID string) (r []models.ChatMessage, err error) {
	return r, g.db.WithContext(ctx).Where("user_id = ?", userID).Order("sort_order").Find(&r).Error
}

func (g *GORM) CreateAppointment(ctx context.Context, a models.Appointment) error {
	return g.db.WithContext(ctx).Create(&a).Error
}

func (g *GORM) AppointmentsByUser(ctx context.Context, userID string) (r []models.Appointment, err error) {
	return r, g.db.WithContext(ctx).Where("user_id = ?", userID).Order("created_at desc").Find(&r).Error
}

func (g *GORM) AppointmentByID(ctx context.Context, userID, id string) (models.Appointment, error) {
	var a models.Appointment
	err := g.db.WithContext(ctx).First(&a, "id = ? AND user_id = ?", id, userID).Error
	return a, mapErr(err)
}

func (g *GORM) SetAppointmentRoom(ctx context.Context, userID, id, roomName, roomURL string) error {
	return g.db.WithContext(ctx).Model(&models.Appointment{}).
		Where("id = ? AND user_id = ?", id, userID).
		Updates(map[string]any{"room_name": roomName, "room_url": roomURL}).Error
}

func (g *GORM) UpdateAppointmentStatus(ctx context.Context, userID, id, status string) error {
	res := g.db.WithContext(ctx).Model(&models.Appointment{}).
		Where("id = ? AND user_id = ?", id, userID).
		Update("status", status)
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return ErrNotFound
	}
	return nil
}

func (g *GORM) CreateDailyLog(ctx context.Context, l models.DailyLog) error {
	return g.db.WithContext(ctx).Create(&l).Error
}

func (g *GORM) DailyLogsByUser(ctx context.Context, userID string) (r []models.DailyLog, err error) {
	return r, g.db.WithContext(ctx).Where("user_id = ?", userID).Order("date desc").Find(&r).Error
}

func (g *GORM) MedicationRemindersByUser(ctx context.Context, userID string) (r []models.MedicationReminder, err error) {
	return r, g.db.WithContext(ctx).Where("user_id = ? AND active = ?", userID, true).Order("sort_order").Find(&r).Error
}

func (g *GORM) ReminderByID(ctx context.Context, userID, id string) (models.MedicationReminder, error) {
	var m models.MedicationReminder
	err := g.db.WithContext(ctx).First(&m, "id = ? AND user_id = ?", id, userID).Error
	return m, mapErr(err)
}

func (g *GORM) CreateDose(ctx context.Context, d models.MedicationDose) error {
	return g.db.WithContext(ctx).Create(&d).Error
}

func (g *GORM) DoseCount(ctx context.Context, userID, reminderID, date string) (int, error) {
	var n int64
	err := g.db.WithContext(ctx).Model(&models.MedicationDose{}).
		Where("user_id = ? AND reminder_id = ? AND date = ?", userID, reminderID, date).
		Count(&n).Error
	return int(n), err
}

func (g *GORM) DosesSince(ctx context.Context, userID, dateFrom string) (int, error) {
	var n int64
	err := g.db.WithContext(ctx).Model(&models.MedicationDose{}).
		Where("user_id = ? AND date >= ?", userID, dateFrom).
		Count(&n).Error
	return int(n), err
}

func (g *GORM) UserByPhone(ctx context.Context, phone string) (models.User, error) {
	var u models.User
	err := g.db.WithContext(ctx).First(&u, "phone = ?", phone).Error
	return u, mapErr(err)
}

func (g *GORM) CreateUser(ctx context.Context, u models.User) error {
	return g.db.WithContext(ctx).Create(&u).Error
}

func mapErr(err error) error {
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return ErrNotFound
	}
	return err
}
