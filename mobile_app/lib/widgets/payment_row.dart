import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_typography.dart';
import '../core/utils/bengali_numbers.dart';

enum PaymentMethod { bkash, nagad }

/// `.pay` — blush row with a label, payment-method badges and a total.
class PaymentRow extends StatelessWidget {
  const PaymentRow({
    super.key,
    required this.label,
    required this.amount,
    this.methods = const [PaymentMethod.bkash, PaymentMethod.nagad],
  });

  final String label;
  final int amount;
  final List<PaymentMethod> methods;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      child: Row(
        children: [
          Flexible(
            child: Text(
              label,
              style: AppTypography.body(size: 13, color: AppColors.inkSoft),
            ),
          ),
          const SizedBox(width: 10),
          for (final m in methods) ...[
            _MethodBadge(method: m),
            const SizedBox(width: 8),
          ],
          const Spacer(),
          Text(
            Bn.taka(amount),
            style: AppTypography.body(
              size: 16,
              weight: FontWeight.w700,
              color: AppColors.pineDeep,
            ),
          ),
        ],
      ),
    );
  }
}

class _MethodBadge extends StatelessWidget {
  const _MethodBadge({required this.method});
  final PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    final isNagad = method == PaymentMethod.nagad;
    final color = isNagad ? AppColors.nagad : AppColors.bkash;
    final border = isNagad ? const Color(0xFFF4D2BF) : const Color(0xFFF0C8D6);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: border),
      ),
      child: Text(
        isNagad ? 'Nagad' : 'bKash',
        style: AppTypography.body(
          size: 11,
          weight: FontWeight.w700,
          color: color,
          height: 1.1,
        ),
      ),
    );
  }
}
