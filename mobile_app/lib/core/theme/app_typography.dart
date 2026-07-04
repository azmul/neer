import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography system.
///
/// Two Bengali type families, mirroring the design:
///  • [display] — *Tiro Bangla* (serif) for headings/hero/brand.
///  • [body]    — *Hind Siliguri* (sans) for everything else.
///
/// Fonts are fetched at runtime via `google_fonts` (cached after first load),
/// so no `.ttf` assets need bundling.
abstract final class AppTypography {
  static TextStyle display({
    double size = 23,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.pineDeep,
    double height = 1.4,
    FontStyle style = FontStyle.normal,
  }) =>
      GoogleFonts.tiroBangla(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        fontStyle: style,
      );

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double height = 1.55,
    double? letterSpacing,
  }) =>
      GoogleFonts.hindSiliguri(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  // ── Named, ready-to-use styles ────────────────────────────────

  /// `.title` — 23px Tiro Bangla, pine-deep.
  static TextStyle get screenTitle => display(size: 23);

  /// Smaller serif sub-heading (jtitle / pkg h3 etc.).
  static TextStyle get titleSm => display(size: 18);

  /// `.eyebrow` — tiny uppercase sage label.
  static TextStyle get eyebrow => body(
        size: 11,
        weight: FontWeight.w600,
        color: AppColors.sage,
        height: 1.2,
        letterSpacing: 2.0,
      );

  /// `.muted` — soft body text.
  static TextStyle get muted =>
      body(size: 13.5, color: AppColors.inkSoft, height: 1.65);

  /// `.btn` label.
  static TextStyle get button =>
      body(size: 15, weight: FontWeight.w600, color: AppColors.white);

  /// `.pill` label.
  static TextStyle get pill => body(
        size: 11.5,
        weight: FontWeight.w600,
        color: AppColors.pine,
        height: 1.2,
      );

  /// Generic card heading (h4 ~14px, 600).
  static TextStyle get cardTitle =>
      body(size: 14, weight: FontWeight.w600, color: AppColors.pineDeep);

  /// Light heading used over dark headers.
  static TextStyle get onDarkTitle =>
      display(size: 21, color: AppColors.onDark);
}
