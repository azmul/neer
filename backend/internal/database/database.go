// Package database wires up the GORM/PostgreSQL connection, runs migrations,
// and seeds the global catalog. Per-user records are provisioned at signup
// (see store.ProvisionUser), not seeded here.
package database

import (
	"log/slog"

	"gorm.io/driver/postgres"
	"gorm.io/gorm"

	"neer-backend/internal/models"
	"neer-backend/internal/seed"
)

// Connect opens a GORM connection to PostgreSQL using the given DSN.
func Connect(dsn string) (*gorm.DB, error) {
	return gorm.Open(postgres.Open(dsn), &gorm.Config{})
}

func allModels() []any {
	return []any{
		// catalog
		&models.Doctor{}, &models.TimeSlot{}, &models.Package{},
		&models.JourneyStep{}, &models.Article{}, &models.LabTest{},
		&models.Clinic{}, &models.QuizQuestion{}, &models.ChatReply{},
		&models.AppText{},
		// accounts
		&models.User{}, &models.OtpCode{},
		// per-user records
		&models.ReportFile{}, &models.Prescription{}, &models.UserProfile{},
		&models.ChatMessage{}, &models.Appointment{}, &models.DailyLog{},
		&models.MedicationReminder{}, &models.MedicationDose{},
	}
}

// Migrate creates/updates the schema for every model.
func Migrate(db *gorm.DB) error {
	return db.AutoMigrate(allModels()...)
}

// SeedCatalog inserts the global catalog into any table that is empty
// (idempotent). Per-user data is not seeded here.
func SeedCatalog(db *gorm.DB, log *slog.Logger) error {
	seeders := []func(*gorm.DB) error{
		func(db *gorm.DB) error { return seedIfEmpty(db, seed.Doctors) },
		func(db *gorm.DB) error { return seedIfEmpty(db, seed.TimeSlots) },
		func(db *gorm.DB) error { return seedIfEmpty(db, seed.Packages) },
		func(db *gorm.DB) error { return seedIfEmpty(db, seed.JourneySteps) },
		func(db *gorm.DB) error { return seedIfEmpty(db, seed.Articles) },
		func(db *gorm.DB) error { return seedIfEmpty(db, seed.LabTests) },
		func(db *gorm.DB) error { return seedIfEmpty(db, seed.Clinics) },
		func(db *gorm.DB) error { return seedIfEmpty(db, seed.QuizQuestions) },
		func(db *gorm.DB) error { return seedIfEmpty(db, seed.ChatReplies) },
		func(db *gorm.DB) error { return seedIfEmpty(db, seed.AppTexts) },
	}
	for _, fn := range seeders {
		if err := fn(db); err != nil {
			return err
		}
	}
	log.Info("catalog seed complete")
	return nil
}

func seedIfEmpty[T any](db *gorm.DB, rows []T) error {
	var count int64
	if err := db.Model(new(T)).Count(&count).Error; err != nil {
		return err
	}
	if count > 0 || len(rows) == 0 {
		return nil
	}
	return db.Create(&rows).Error
}
