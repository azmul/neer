import 'package:json_annotation/json_annotation.dart';

import 'appointment.dart';

part 'today.g.dart';

/// Home-screen aggregate: at-a-glance status for today.
@JsonSerializable()
class Today {
  const Today({
    required this.checkedInToday,
    required this.medsDue,
    required this.medsTaken,
    required this.journeyHint,
    this.nextAppointment,
  });

  final bool checkedInToday;
  final int medsDue;
  final int medsTaken;

  /// Title of the current ("now") journey step.
  final String journeyHint;

  /// The next booked appointment, if any.
  final Appointment? nextAppointment;

  factory Today.fromJson(Map<String, dynamic> json) => _$TodayFromJson(json);
  Map<String, dynamic> toJson() => _$TodayToJson(this);
}
