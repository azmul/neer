import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';

/// The recurring pine-gradient header band (Home, Subscribe, Profile,
/// Partner, Result). Optionally rounds its bottom corners.
class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    required this.child,
    this.gradient = AppColors.headerGradient,
    this.roundedBottom = false,
    this.padding = const EdgeInsets.fromLTRB(22, 22, 22, 30),
    this.alignment,
  });

  final Widget child;
  final Gradient gradient;
  final bool roundedBottom;
  final EdgeInsetsGeometry padding;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      alignment: alignment,
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: roundedBottom ? AppRadius.headerBottom : null,
      ),
      child: child,
    );
  }
}
