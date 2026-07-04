import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_typography.dart';

/// Small rounded status chip — `.pill` (sage) and `.pill.warm` (apricot).
class NeerPill extends StatelessWidget {
  const NeerPill({
    super.key,
    required this.label,
    this.leading,
    this.warm = false,
  });

  final String label;

  /// Optional leading glyph (emoji string), e.g. "🔒".
  final String? leading;
  final bool warm;

  @override
  Widget build(BuildContext context) {
    final bg = warm ? AppColors.apricotSoft : AppColors.sageSoft;
    final fg = warm ? AppColors.warmText : AppColors.pine;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.pillRadius),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            Text(leading!, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 6),
          ],
          Text(label, style: AppTypography.pill.copyWith(color: fg)),
        ],
      ),
    );
  }
}
