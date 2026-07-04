import 'package:json_annotation/json_annotation.dart';

part 'lab_test.g.dart';

/// A diagnostic test offered on the Tests booking screen.
@JsonSerializable()
class LabTest {
  const LabTest({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.defaultSelected = false,
  });

  final String id;
  final String title;
  final String description;

  /// Price in Taka.
  final int price;

  /// Whether the test starts pre-selected (matches the design's two `.sel`).
  final bool defaultSelected;

  factory LabTest.fromJson(Map<String, dynamic> json) => _$LabTestFromJson(json);
  Map<String, dynamic> toJson() => _$LabTestToJson(this);
}
