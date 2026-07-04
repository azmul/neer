import 'package:json_annotation/json_annotation.dart';

part 'medication_reminder.g.dart';

/// A medication reminder with today's taken count (adherence tracking).
@JsonSerializable()
class MedicationReminder {
  const MedicationReminder({
    required this.id,
    required this.name,
    required this.instructions,
    required this.emoji,
    required this.times,
    required this.takenToday,
  });

  final String id;
  final String name;
  final String instructions;
  final String emoji;

  /// Scheduled clock times, e.g. `["08:00"]`.
  final List<String> times;

  /// Doses marked taken today (0..times.length).
  final int takenToday;

  factory MedicationReminder.fromJson(Map<String, dynamic> json) =>
      _$MedicationReminderFromJson(json);
  Map<String, dynamic> toJson() => _$MedicationReminderToJson(this);
}
