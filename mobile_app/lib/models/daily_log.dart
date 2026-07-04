import 'package:json_annotation/json_annotation.dart';

part 'daily_log.g.dart';

/// A per-user daily symptom/mood check-in.
@JsonSerializable()
class DailyLog {
  const DailyLog({
    required this.id,
    required this.date,
    required this.mood,
    required this.symptoms,
    required this.note,
  });

  final String id;

  /// ISO date `YYYY-MM-DD`.
  final String date;

  /// Mood key, e.g. `hopeful` | `calm` | `anxious` | `low`.
  final String mood;
  final List<String> symptoms;
  final String note;

  factory DailyLog.fromJson(Map<String, dynamic> json) =>
      _$DailyLogFromJson(json);
  Map<String, dynamic> toJson() => _$DailyLogToJson(this);
}
