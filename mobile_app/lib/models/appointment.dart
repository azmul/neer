import 'package:json_annotation/json_annotation.dart';

part 'appointment.g.dart';

/// A persisted consultation booking.
@JsonSerializable()
class Appointment {
  const Appointment({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.slotId,
    required this.slotLabel,
    required this.mode,
    required this.status,
    required this.fee,
  });

  final String id;
  final String doctorId;
  final String doctorName;
  final String slotId;
  final String slotLabel;

  /// `audio` | `video`.
  final String mode;

  /// `booked` | `cancelled` | `completed`.
  final String status;
  final int fee;

  factory Appointment.fromJson(Map<String, dynamic> json) =>
      _$AppointmentFromJson(json);
  Map<String, dynamic> toJson() => _$AppointmentToJson(this);
}
