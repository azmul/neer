import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_typography.dart';

/// Soft reassurance banner — `.reassure` (sage) and the warm `.transp` variant.
class ReassureBanner extends StatelessWidget {
  const ReassureBanner({
    super.key,
    required this.emoji,
    required this.text,
    this.warm = false,
  });

  final String emoji;
  final String text;

  /// `true` → apricot background with warm-brown text (transparency banner).
  final bool warm;

  @override
  Widget build(BuildContext context) {
    final bg = warm ? AppColors.apricotSoft : AppColors.sageSoft;
    final fg = warm ? const Color(0xFF8A4D23) : AppColors.pine;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: AppTypography.body(size: 12, color: fg, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
