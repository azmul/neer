import 'package:json_annotation/json_annotation.dart';

part 'quiz_question.g.dart';

/// One screening-quiz step. Ported from the prototype's `QUIZ` array.
@JsonSerializable()
class QuizQuestion {
  const QuizQuestion({
    required this.question,
    required this.subtitle,
    required this.reassure,
    required this.options,
  });

  /// Headline (`q`).
  final String question;

  /// Supporting line under the headline (`s`).
  final String subtitle;

  /// Reassurance shown in the soft banner (`r`).
  final String reassure;

  /// Selectable answer labels (`o`).
  final List<String> options;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) =>
      _$QuizQuestionFromJson(json);
  Map<String, dynamic> toJson() => _$QuizQuestionToJson(this);
}
