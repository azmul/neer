/// Spacing scale derived from the design's recurring paddings/gaps.
/// The design mostly uses 6 / 10 / 12 / 16 / 18 / 22 px rhythm.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 18;

  /// Standard horizontal screen padding (`.pad { padding: 18px 22px }`).
  static const double screenH = 22;
  static const double screenV = 18;

  static const double xxl = 24;
  static const double huge = 30;
}
