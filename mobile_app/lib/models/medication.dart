import 'package:json_annotation/json_annotation.dart';

part 'medication.g.dart';

/// A single line on the digital prescription (medicine or advice).
@JsonSerializable()
class Medication {
  const Medication({
    required this.name,
    required this.instructions,
    this.emoji = '💊',
  });

  final String name;

  /// Dosage / advice text.
  final String instructions;
  final String emoji;

  factory Medication.fromJson(Map<String, dynamic> json) =>
      _$MedicationFromJson(json);
  Map<String, dynamic> toJson() => _$MedicationToJson(this);
}
