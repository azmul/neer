import 'package:flutter/material.dart';

/// Centralized color palette, mapped 1:1 from the design's CSS custom
/// properties (`:root` variables) so future design tweaks live in one place.
abstract final class AppColors {
  // ── Brand greens ──────────────────────────────────────────────
  static const Color pine = Color(0xFF1F4D42); // --pine  (primary)
  static const Color pineDeep = Color(0xFF163A32); // --pine-deep
  static const Color pineGradientEnd = Color(0xFF28604F); // header gradient end
  static const Color sage = Color(0xFF7BA693); // --sage
  static const Color sageSoft = Color(0xFFD9E7DF); // --sage-soft

  // ── Warm accents ──────────────────────────────────────────────
  static const Color apricot = Color(0xFFEE9F6F); // --apricot (secondary)
  static const Color apricotSoft = Color(0xFFF8E2D2); // --apricot-soft
  static const Color apricotInk = Color(0xFF3A2113); // text on apricot
  static const Color warmText = Color(0xFFB5632E); // warm accent text

  // ── Neutrals / surfaces ───────────────────────────────────────
  static const Color cream = Color(0xFFFBF7F0); // --cream  (scaffold bg)
  static const Color blush = Color(0xFFF6ECE3); // --blush
  static const Color white = Color(0xFFFFFFFF); // --white
  static const Color line = Color(0xFFE6DDD1); // --line   (borders)

  // ── Ink (text) ────────────────────────────────────────────────
  static const Color ink = Color(0xFF1A2421); // --ink
  static const Color inkSoft = Color(0xFF5A6B63); // --ink-soft

  // ── On-dark text (used over pine gradients) ───────────────────
  static const Color onDark = Color(0xFFEAF2EE);
  static const Color onDarkSoft = Color(0xFFBCD2C8);

  // ── Status / payment accents ──────────────────────────────────
  static const Color bkash = Color(0xFFD23A6E);
  static const Color nagad = Color(0xFFE8682D);
  static const Color callEnd = Color(0xFFD9534F);

  // ── Gradients ─────────────────────────────────────────────────
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [pine, pineGradientEnd],
  );

  static const LinearGradient callGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [pineDeep, Color(0xFF0E2620)],
  );

  static const LinearGradient resultHero = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [pine, Color(0xFF28604F)],
  );

  // Progress-bar fill (sage → pine).
  static const LinearGradient progressFill = LinearGradient(
    colors: [sage, pine],
  );
}
