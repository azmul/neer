import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import '../../core/theme/theme.dart';
import '../../models/models.dart';
import '../../providers/data_providers.dart';
import '../../widgets/widgets.dart';

/// Journey dashboard: greeting header, "next step" card, vertical timeline,
/// and a shortcut into the Learn library.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topInset = MediaQuery.of(context).padding.top;
    final journey = ref.watch(journeyProvider);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header ──────────────────────────────────────────
            GradientHeader(
              roundedBottom: true,
              padding: EdgeInsets.fromLTRB(22, topInset + 18, 22, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'শুভ সকাল,',
                    style: AppTypography.body(
                      size: 13,
                      color: AppColors.onDarkSoft,
                      weight: FontWeight.w300,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'আপনার যাত্রা',
                    style: AppTypography.display(
                      size: 21,
                      color: AppColors.onDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _NextStepCard(onTap: () => context.go(Routes.book)),
                ],
              ),
            ),

            // ── Journey ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'আপনার ফার্টিলিটি জার্নি',
                    style: AppTypography.display(
                      size: 18,
                      color: AppColors.pineDeep,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const MutedText(
                    'প্রতিটি ধাপে আমরা পাশে আছি। তাড়াহুড়ো নেই।',
                  ),
                  const SizedBox(height: 16),
                  AsyncValueView<List<JourneyStep>>(
                    value: journey,
                    data: (steps) => Column(
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          FadeSlideIn(
                            delay: Duration(milliseconds: 60 * i),
                            child: _StepRow(
                              step: steps[i],
                              isLast: i == steps.length - 1,
                              onTap: steps[i].route == null
                                  ? null
                                  : () => context.go(steps[i].route!),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  _LearnEntry(onTap: () => context.go(Routes.learn)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextStepCard extends StatelessWidget {
  const _NextStepCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NeerCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      boxShadow: AppShadows.floating,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.apricotSoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Text('🩺', style: TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'পরবর্তী ধাপ',
                  style: AppTypography.body(
                    size: 11,
                    weight: FontWeight.w700,
                    color: AppColors.apricot,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'প্রথম কনসালটেশন বুক করুন',
                  style: AppTypography.body(
                    size: 14.5,
                    weight: FontWeight.w600,
                    color: AppColors.pineDeep,
                  ),
                ),
                Text(
                  'ডা. ফারহানার সঙ্গে কথা বলুন',
                  style: AppTypography.body(size: 12, color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.pine,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_forward,
              color: AppColors.white,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.isLast, this.onTap});

  final JourneyStep step;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final titleColor = switch (step.status) {
      JourneyStatus.todo => AppColors.inkSoft,
      JourneyStatus.now => AppColors.pineDeep,
      JourneyStatus.done => AppColors.ink,
    };

    final row = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                _Node(status: step.status),
                if (!isLast)
                  const Expanded(
                    child: VerticalDivider(
                      color: AppColors.line,
                      thickness: 2,
                      width: 2,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: AppTypography.body(
                      size: 14.5,
                      weight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    step.description,
                    style: AppTypography.body(
                      size: 12,
                      color: AppColors.inkSoft,
                      height: 1.5,
                    ),
                  ),
                  if (step.tag != null) ...[
                    const SizedBox(height: 7),
                    _StepTag(text: step.tag!, status: step.status),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return row;
    return TapScale(onTap: onTap, child: row);
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.status});
  final JourneyStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case JourneyStatus.done:
        return Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.sage,
            shape: BoxShape.circle,
          ),
          child: const Text(
            '✓',
            style: TextStyle(color: AppColors.white, fontSize: 11, height: 1),
          ),
        );
      case JourneyStatus.now:
        return Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: AppColors.apricot,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: AppColors.apricotSoft, spreadRadius: 5),
            ],
          ),
        );
      case JourneyStatus.todo:
        return Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.line, width: 2),
          ),
        );
    }
  }
}

class _StepTag extends StatelessWidget {
  const _StepTag({required this.text, required this.status});
  final String text;
  final JourneyStatus status;

  @override
  Widget build(BuildContext context) {
    final isNow = status == JourneyStatus.now;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: isNow ? AppColors.apricot : AppColors.sageSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: AppTypography.body(
          size: 11,
          weight: FontWeight.w600,
          color: isNow ? AppColors.apricotInk : AppColors.pine,
          height: 1.1,
        ),
      ),
    );
  }
}

class _LearnEntry extends StatelessWidget {
  const _LearnEntry({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.blush,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Text('📚', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'জানুন — সৎ, সহজ তথ্য',
                    style: AppTypography.body(
                      size: 13.5,
                      weight: FontWeight.w600,
                      color: AppColors.pineDeep,
                    ),
                  ),
                  Text(
                    'লজ্জা নয় — জানাই প্রথম পদক্ষেপ।',
                    style: AppTypography.body(
                      size: 11.5,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.inkSoft),
          ],
        ),
      ),
    );
  }
}
