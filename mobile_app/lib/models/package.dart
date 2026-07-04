import 'package:json_annotation/json_annotation.dart';

part 'package.g.dart';

/// A subscription package on the Subscribe screen.
@JsonSerializable()
class Package {
  const Package({
    required this.id,
    required this.name,
    required this.price,
    required this.period,
    required this.description,
    required this.features,
    this.featured = false,
    this.badge,
  });

  final String id;
  final String name;

  /// Numeric price in Taka (formatted with [Bn.taka] at the UI layer).
  final int price;

  /// Billing period label, e.g. "/ কনসালটেশন" or "/ ৩ মাস".
  final String period;
  final String description;
  final List<String> features;

  /// Highlighted (apricot border + glow) — the "most popular" plan.
  final bool featured;

  /// Ribbon text shown when [featured], e.g. "সবচেয়ে জনপ্রিয়".
  final String? badge;

  factory Package.fromJson(Map<String, dynamic> json) => _$PackageFromJson(json);
  Map<String, dynamic> toJson() => _$PackageToJson(this);
}
