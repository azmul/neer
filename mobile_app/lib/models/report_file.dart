import 'package:json_annotation/json_annotation.dart';

part 'report_file.g.dart';

/// Review state of an uploaded medical report.
/// Wire values match the constant names: `interpreted` | `reviewing`.
enum ReportStatus {
  /// "ব্যাখ্যা হয়েছে" — interpreted by the doctor (sage chip).
  interpreted,

  /// "পর্যালোচনায়" — under review (apricot chip).
  reviewing,
}

/// An uploaded report/record on the Reports screen.
@JsonSerializable()
class ReportFile {
  const ReportFile({
    required this.id,
    required this.title,
    required this.date,
    required this.pages,
    required this.status,
    required this.emoji,
    this.fileUrl,
  });

  final String id;
  final String title;

  /// Display date, e.g. "২২ জুন".
  final String date;
  final int pages;

  @JsonKey(unknownEnumValue: ReportStatus.reviewing)
  final ReportStatus status;
  final String emoji;

  /// Relative path to fetch the uploaded file (null for seeded reports).
  final String? fileUrl;

  factory ReportFile.fromJson(Map<String, dynamic> json) =>
      _$ReportFileFromJson(json);
  Map<String, dynamic> toJson() => _$ReportFileToJson(this);
}
