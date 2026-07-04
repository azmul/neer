import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:neer/core/router/route_names.dart';
import 'package:neer/core/theme/theme.dart';
import 'package:neer/core/utils/bengali_numbers.dart';
import 'package:neer/models/models.dart';
import 'package:neer/providers/data_providers.dart';
import 'package:neer/providers/quiz_provider.dart';
import 'package:neer/widgets/widgets.dart';

/// Six-step screening quiz driven by [quizProvider].
class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: AsyncValueView<List<QuizQuestion>>(
          value: ref.watch(quizQuestionsProvider),
          data: (_) => _QuizBody(),
        ),
      ),
    );
  }
}

/// The quiz form itself, shown once questions have loaded.
class _QuizBody extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(quizProvider);
    final n = ref.read(quizProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ধাপ ${Bn.of(state.currentIndex + 1)} / ${Bn.of(state.total)}',
                style: AppTypography.body(
                      size: 11,
                      weight: FontWeight.w600,
                      color: AppColors.sage,
                      letterSpacing: 2,
                    ),
                  ),
                  NeerPill(
                    leading: '⏱',
                    label: '${Bn.of(state.remaining)} প্রশ্ন বাকি',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              NeerProgressBar(value: state.progress),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: child,
                ),
                child: Column(
                  key: ValueKey<int>(state.currentIndex),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ScreenTitle(state.current.question),
                    const SizedBox(height: 6),
                    MutedText(state.current.subtitle),
                    const SizedBox(height: 18),
                    for (var i = 0; i < state.current.options.length; i++)
                      _Option(
                        text: state.current.options[i],
                        selected: state.selected == i,
                        onTap: () => n.select(i),
                      ),
                    const SizedBox(height: 6),
                    ReassureBanner(emoji: '🤍', text: state.current.reassure),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  SizedBox(
                    width: 56,
                    child: NeerButton.ghost(
                      label: '←',
                      expanded: false,
                      onPressed: () {
                        if (n.previous()) context.go(Routes.welcome);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: NeerButton(
                      label: state.isLast ? 'শেষ করুন' : 'পরবর্তী',
                      onPressed: state.canAdvance
                          ? () {
                              if (n.next()) context.go(Routes.result);
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
  }
}

/// A single tappable answer tile (`.opt`).
class _Option extends StatelessWidget {
  const _Option({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapScale(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF2F7F4) : AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.button),
          border: Border.all(
            color: selected ? AppColors.pine : AppColors.line,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 21,
              height: 21,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.pine : Colors.transparent,
                border: Border.all(
                  color: selected ? AppColors.pine : AppColors.line,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.white,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                text,
                style: AppTypography.body(
                  size: 14.5,
                  weight: FontWeight.w500,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
