package store

import (
	"context"
	"time"

	"gorm.io/gorm"
	"gorm.io/gorm/clause"

	"neer-backend/internal/models"
	"neer-backend/internal/seed"
)

func (g *GORM) UpsertOTP(ctx context.Context, o models.OtpCode) error {
	return g.db.WithContext(ctx).Clauses(clause.OnConflict{
		Columns:   []clause.Column{{Name: "phone"}},
		DoUpdates: clause.AssignmentColumns([]string{"code_hash", "expires_at", "attempts", "last_sent"}),
	}).Create(&o).Error
}

func (g *GORM) OTP(ctx context.Context, phone string) (models.OtpCode, error) {
	var o models.OtpCode
	err := g.db.WithContext(ctx).First(&o, "phone = ?", phone).Error
	return o, mapErr(err)
}

func (g *GORM) DeleteOTP(ctx context.Context, phone string) error {
	return g.db.WithContext(ctx).Delete(&models.OtpCode{}, "phone = ?", phone).Error
}

func (g *GORM) BumpOTPAttempts(ctx context.Context, phone string) error {
	return g.db.WithContext(ctx).Model(&models.OtpCode{}).
		Where("phone = ?", phone).
		UpdateColumn("attempts", gorm.Expr("attempts + 1")).Error
}

// DeleteExpiredOTPs removes codes past their expiry (housekeeping job).
func (g *GORM) DeleteExpiredOTPs(ctx context.Context, now time.Time) (int64, error) {
	res := g.db.WithContext(ctx).Where("expires_at < ?", now).Delete(&models.OtpCode{})
	return res.RowsAffected, res.Error
}

// ProvisionUser creates the per-user records for a newly registered user in a
// single transaction: profile, uploaded reports, e-prescription, chat thread.
func (g *GORM) ProvisionUser(ctx context.Context, userID string) error {
	return g.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		profile := seed.ProfileFor(userID)
		if err := tx.Create(&profile).Error; err != nil {
			return err
		}
		reports := seed.ReportsFor(userID)
		if len(reports) > 0 {
			if err := tx.Create(&reports).Error; err != nil {
				return err
			}
		}
		rx := seed.PrescriptionFor(userID)
		if err := tx.Create(&rx).Error; err != nil {
			return err
		}
		// Medication reminders derived from the prescribed medicines (💊 lines).
		reminders := seed.MedicationRemindersFor(userID, rx.Medications)
		if len(reminders) > 0 {
			if err := tx.Create(&reminders).Error; err != nil {
				return err
			}
		}
		msgs := seed.ChatMessagesFor(userID)
		if len(msgs) > 0 {
			if err := tx.Create(&msgs).Error; err != nil {
				return err
			}
		}
		return nil
	})
}
