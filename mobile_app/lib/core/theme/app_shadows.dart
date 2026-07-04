import 'package:flutter/material.dart';

/// Soft elevation shadows matching the design's pine-tinted drop shadows.
abstract final class AppShadows {
  /// Generic soft card lift.
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x1A163A32), // rgba(22,58,50,.10)
      blurRadius: 30,
      offset: Offset(0, 14),
      spreadRadius: -22,
    ),
  ];

  /// Stronger lift for floating cards (next-card, welcome-card).
  static const List<BoxShadow> floating = [
    BoxShadow(
      color: Color(0x40163A32), // rgba(22,58,50,.25)
      blurRadius: 40,
      offset: Offset(0, 16),
      spreadRadius: -24,
    ),
  ];

  /// Apricot-tinted glow for the featured package card.
  static const List<BoxShadow> featured = [
    BoxShadow(
      color: Color(0x80EE9F6F),
      blurRadius: 36,
      offset: Offset(0, 16),
      spreadRadius: -24,
    ),
  ];
}
