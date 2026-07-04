import 'package:json_annotation/json_annotation.dart';

part 'doctor.g.dart';

/// A BMDC-registered specialist shown on the Booking screen.
@JsonSerializable()
class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.experienceYears,
    required this.bmdcReg,
    required this.emoji,
  });

  final String id;
  final String name;
  final String specialty;
  final double rating;
  final int experienceYears;
  final String bmdcReg;

  /// Emoji avatar stand-in (👩‍⚕️ / 👨‍⚕️).
  final String emoji;

  factory Doctor.fromJson(Map<String, dynamic> json) => _$DoctorFromJson(json);
  Map<String, dynamic> toJson() => _$DoctorToJson(this);
}
