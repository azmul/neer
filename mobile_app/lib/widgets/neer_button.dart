import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_typography.dart';
import 'tap_scale.dart';

/// The three button styles from the design's `.btn`, `.btn.alt`, `.btn.ghost`.
enum NeerButtonVariant { primary, alt, ghost }

/// App-wide button. Full-width by default (matching the design), with a
/// tap-scale + ink interaction and disabled state.
class NeerButton extends StatelessWidget {
  const NeerButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = NeerButtonVariant.primary,
    this.icon,
    this.expanded = true,
  });

  const NeerButton.alt({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expanded = true,
  }) : variant = NeerButtonVariant.alt;

  const NeerButton.ghost({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expanded = true,
  }) : variant = NeerButtonVariant.ghost;

  final String label;
  final VoidCallback? onPressed;
  final NeerButtonVariant variant;

  /// Optional leading icon (e.g. an arrow or emoji-backed [Icon]).
  final Widget? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final (Color bg, Color fg, Border? border) = switch (variant) {
      NeerButtonVariant.primary => (AppColors.pine, AppColors.white, null),
      NeerButtonVariant.alt => (AppColors.apricot, AppColors.apricotInk, null),
      NeerButtonVariant.ghost => (
          Colors.transparent,
          AppColors.pine,
          Border.all(color: AppColors.line, width: 1.5),
        ),
    };

    final content = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          IconTheme(data: IconThemeData(color: fg, size: 18), child: icon!),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.button.copyWith(color: fg),
          ),
        ),
      ],
    );

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: TapScale(
        enabled: enabled,
        onTap: onPressed,
        child: Material(
          color: bg,
          borderRadius: AppRadius.buttonRadius,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: AppRadius.buttonRadius,
              border: border,
            ),
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
            child: content,
          ),
        ),
      ),
    );
  }
}
