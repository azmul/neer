import 'package:json_annotation/json_annotation.dart';

part 'time_slot.g.dart';

/// A bookable consultation time slot.
@JsonSerializable()
class TimeSlot {
  const TimeSlot({
    required this.id,
    required this.label,
    this.available = true,
  });

  final String id;

  /// Display label, already in Bengali numerals (e.g. "৬:০০").
  final String label;

  /// `false` renders as struck-through/disabled (`.slot.off`).
  final bool available;

  factory TimeSlot.fromJson(Map<String, dynamic> json) =>
      _$TimeSlotFromJson(json);
  Map<String, dynamic> toJson() => _$TimeSlotToJson(this);
}
