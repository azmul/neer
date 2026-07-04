import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';

/// Themed loading spinner used across data screens.
class NeerLoader extends StatelessWidget {
  const NeerLoader({super.key, this.padding = const EdgeInsets.all(40)});
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: padding,
        child: const SizedBox(
          width: 30,
          height: 30,
          child: CircularProgressIndicator(
            strokeWidth: 2.6,
            color: AppColors.sage,
          ),
        ),
      ),
    );
  }
}

/// Renders an [AsyncValue] with consistent loading/error states so screens
/// only supply the success [data] builder. The error state shows a friendly
/// message (never the raw exception) with an optional retry action.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;

  /// Optional retry action (e.g. `() => ref.invalidate(provider)`).
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => const NeerLoader(),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.genericError,
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  size: 14,
                  weight: FontWeight.w600,
                  color: AppColors.pineDeep,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppStrings.genericErrorHint,
                textAlign: TextAlign.center,
                style: AppTypography.muted,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 14),
                TextButton(
                  onPressed: onRetry,
                  child: Text(AppStrings.retry),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
