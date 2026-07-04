import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import 'tap_scale.dart';

/// The design's `.card`: white surface, hairline border, 18px radius, padding.
/// Colors/border/shadow are overridable for the tinted variants (blush, sage).
class NeerCard extends StatelessWidget {
  const NeerCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.white,
    this.borderColor = AppColors.line,
    this.radius = AppRadius.card,
    this.boxShadow,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double radius;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: boxShadow,
      ),
      child: child,
    );

    if (onTap == null) return card;
    return TapScale(onTap: onTap, child: card);
  }
}
