import 'package:json_annotation/json_annotation.dart';

part 'journey_step.g.dart';

/// Progress state of a single step in the fertility journey timeline.
/// Wire values match the constant names: `done` | `now` | `todo`.
enum JourneyStatus { done, now, todo }

/// One node in the Home/Journey vertical timeline.
@JsonSerializable()
class JourneyStep {
  const JourneyStep({
    required this.title,
    required this.description,
    required this.status,
    this.tag,
    this.route,
  });

  final String title;
  final String description;

  @JsonKey(unknownEnumValue: JourneyStatus.todo)
  final JourneyStatus status;

  /// Optional chip text ("শেষ হয়েছে" / "এখন এই ধাপে").
  final String? tag;

  /// Optional destination route when the step is tappable.
  final String? route;

  factory JourneyStep.fromJson(Map<String, dynamic> json) =>
      _$JourneyStepFromJson(json);
  Map<String, dynamic> toJson() => _$JourneyStepToJson(this);
}
