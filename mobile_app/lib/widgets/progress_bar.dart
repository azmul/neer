import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Quiz progress bar — a sage→pine fill that animates to [value] (0–1),
/// mirroring the design's `transition: width .4s ease`.
class NeerProgressBar extends StatelessWidget {
  const NeerProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: Container(
        height: 6,
        color: AppColors.line,
        child: Align(
          alignment: Alignment.centerLeft,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0, 1)),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            builder: (context, v, _) => FractionallySizedBox(
              widthFactor: v,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.progressFill,
                  borderRadius: BorderRadius.all(Radius.circular(100)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
