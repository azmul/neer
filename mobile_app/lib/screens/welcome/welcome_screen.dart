import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/router/route_names.dart';
import '../../core/theme/theme.dart';
import '../../providers/quiz_provider.dart';
import '../../widgets/widgets.dart';

/// First screen: privacy/trust framing + the "start privately" CTA.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Pine gradient hero ──────────────────────────────
            Container(
              decoration:
                  const BoxDecoration(gradient: AppColors.headerGradient),
              padding: EdgeInsets.fromLTRB(26, topInset + 40, 26, 44),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.apricot,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          AppStrings.brandMark,
                          style: AppTypography.display(
                            size: 22,
                            color: AppColors.apricotInk,
                            height: 1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppStrings.brand,
                        style: AppTypography.display(
                          size: 22,
                          color: AppColors.onDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Text.rich(
                    TextSpan(
                      style: AppTypography.display(
                        size: 30,
                        color: AppColors.onDark,
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(text: 'যে যাত্রায় আপনি '),
                        TextSpan(
                          text: 'একা নন',
                          style: AppTypography.display(
                            size: 30,
                            color: AppColors.apricot,
                            height: 1.5,
                            style: FontStyle.italic,
                          ),
                        ),
                        const TextSpan(text: '।\nপ্রথম প্রশ্ন থেকে পাশে।'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: Text(
                      'সন্তান নেওয়ার পথে বিভ্রান্তি, প্রশ্ন আর অপেক্ষা — সবটুকু গোপনে, একজন বিশেষজ্ঞের হাত ধরে।',
                      style: AppTypography.body(
                        size: 14.5,
                        color: AppColors.onDarkSoft,
                        weight: FontWeight.w300,
                        height: 1.7,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Trust card (overlapping the gradient) ───────────
            Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: NeerCard(
                  radius: 22,
                  padding: const EdgeInsets.all(20),
                  boxShadow: AppShadows.floating,
                  child: Column(
                    children: [
                      const _TrustRow(
                        emoji: '🔒',
                        title: AppStrings.fullyPrivate,
                        body: 'আপনার পরিচয় ও তথ্য এনক্রিপ্টেড। কেউ জানবে না।',
                        first: true,
                      ),
                      const _TrustRow(
                        emoji: '🩺',
                        title: 'নিবন্ধিত বিশেষজ্ঞ',
                        body: 'BMDC-নিবন্ধিত ফার্টিলিটি ডাক্তার ও কাউন্সেলর।',
                      ),
                      const _TrustRow(
                        emoji: '🌱',
                        title: 'দম্পতি একসঙ্গে',
                        body:
                            'স্বামী-স্ত্রী দুজনের জন্যই — দোষারোপ নয়, সমাধান।',
                      ),
                      const SizedBox(height: 16),
                      NeerButton.alt(
                        label: 'গোপনে শুরু করুন',
                        onPressed: () {
                          ref.read(quizProvider.notifier).restart();
                          context.go(Routes.quiz);
                        },
                      ),
                      const SizedBox(height: 9),
                      NeerButton.ghost(
                        label: 'আমার ইতিমধ্যে অ্যাকাউন্ট আছে',
                        onPressed: () => context.go(Routes.home),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 30, 24),
              child: MutedText(
                'শুরু করলে আপনি আমাদের গোপনীয়তা নীতি ও সম্মতিতে রাজি হচ্ছেন।',
                align: TextAlign.center,
                size: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrustRow extends StatelessWidget {
  const _TrustRow({
    required this.emoji,
    required this.title,
    required this.body,
    this.first = false,
  });

  final String emoji;
  final String title;
  final String body;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!first)
          const Divider(color: AppColors.line, height: 1, thickness: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.body(
                        size: 14,
                        weight: FontWeight.w600,
                        color: AppColors.pineDeep,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: AppTypography.body(
                        size: 12.5,
                        color: AppColors.inkSoft,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
