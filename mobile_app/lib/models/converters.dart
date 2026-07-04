import 'dart:ui';

import 'package:json_annotation/json_annotation.dart';

/// Parses a `#RRGGBB` (or `#AARRGGBB`) hex string into a [Color].
Color hexToColor(String hex) {
  final h = hex.replaceFirst('#', '').trim();
  final value = int.parse(h.length <= 6 ? 'FF$h' : h, radix: 16);
  return Color(value);
}

/// (De)serializes a [Color] as a `#RRGGBB` hex string — the backend's wire
/// format for article gradients. Applied per-element to `List<Color>` fields.
class HexColorConverter implements JsonConverter<Color, String> {
  const HexColorConverter();

  @override
  Color fromJson(String json) => hexToColor(json);

  @override
  String toJson(Color color) {
    final rgb = color.toARGB32() & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}
