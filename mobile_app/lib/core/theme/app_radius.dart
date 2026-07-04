import 'package:flutter/widgets.dart';

/// Border-radius scale from the design (cards 18, inputs 15, pills 100, etc.).
abstract final class AppRadius {
  static const double sm = 9;
  static const double md = 11;
  static const double input = 13;
  static const double button = 15;
  static const double card = 18;
  static const double lg = 20;
  static const double xl = 22;
  static const double pill = 100;

  static const BorderRadius cardRadius =
      BorderRadius.all(Radius.circular(card));
  static const BorderRadius buttonRadius =
      BorderRadius.all(Radius.circular(button));
  static const BorderRadius pillRadius =
      BorderRadius.all(Radius.circular(pill));

  /// Rounded-bottom radius for gradient headers (`border-radius:0 0 26px 26px`).
  static const BorderRadius headerBottom = BorderRadius.vertical(
    bottom: Radius.circular(26),
  );
}
