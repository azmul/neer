import 'package:json_annotation/json_annotation.dart';

part 'clinic.g.dart';

/// A short fact chip on a clinic card (some have a bold-highlighted value).
@JsonSerializable()
class ClinicFact {
  const ClinicFact({required this.label, this.value});

  /// Leading text, e.g. "সফলতা" or "⭐ ৪.৮".
  final String label;

  /// Optional bold (pine) value, e.g. "৪০–৪৫%".
  final String? value;

  factory ClinicFact.fromJson(Map<String, dynamic> json) =>
      _$ClinicFactFromJson(json);
  Map<String, dynamic> toJson() => _$ClinicFactToJson(this);
}

/// A নীড়-verified clinic in the Referral directory.
@JsonSerializable()
class Clinic {
  const Clinic({
    required this.id,
    required this.name,
    required this.location,
    required this.facts,
    this.verified = true,
    this.emoji = '🏥',
  });

  final String id;
  final String name;
  final String location;
  final List<ClinicFact> facts;
  final bool verified;
  final String emoji;

  factory Clinic.fromJson(Map<String, dynamic> json) => _$ClinicFromJson(json);
  Map<String, dynamic> toJson() => _$ClinicToJson(this);
}
