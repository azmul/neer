import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/bengali_numbers.dart';
import '../../widgets/widgets.dart';

/// Quiz result: a reassuring hero + a 3-step personalized plan preview.
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  static const _plan = [
    (
      'বিশেষজ্ঞের সঙ্গে কথা',
      'একজন BMDC-নিবন্ধিত ফার্টিলিটি ডাক্তারের সঙ্গে প্রথম কনসালটেশন।',
    ),
    (
      'কিছু প্রাথমিক টেস্ট',
      'সম্ভবত হরমোন ও সিমেন অ্যানালাইসিস — হোম স্যাম্পল কালেকশন সম্ভব।',
    ),
    (
      'চলমান কাউন্সেলিং',
      'পুরো পথজুড়ে মানসিক সাপোর্ট ও যেকোনো প্রশ্নের উত্তর।',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Hero ────────────────────────────────────────────
            Container(
              decoration: const BoxDecoration(gradient: AppColors.resultHero),
              padding: EdgeInsets.fromLTRB(24, topInset + 34, 24, 26),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.apricot,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '✓',
                      style: TextStyle(
                        fontSize: 34,
                        color: AppColors.apricotInk,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'আপনার যাত্রা প্রস্তুত',
                    style: AppTypography.display(
                      size: 24,
                      color: AppColors.onDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'আপনার উত্তরের ভিত্তিতে আমরা একটি ব্যক্তিগত পরিকল্পনা সাজিয়েছি। '
                    'মনে রাখবেন — অনেক দম্পতির ব্যয়বহুল চিকিৎসা লাগেই না, শুধু সঠিক দিকনির্দেশনা দরকার।',
                    textAlign: TextAlign.center,
                    style: AppTypography.body(
                      size: 13.5,
                      color: AppColors.onDarkSoft,
                      weight: FontWeight.w300,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),

            // ── Plan ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionLabel('আপনার জন্য পরবর্তী ধাপ'),
                  const SizedBox(height: 10),
                  NeerCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Column(
                      children: [
                        for (var i = 0; i < _plan.length; i++)
                          _PlanRow(
                            number: i + 1,
                            title: _plan[i].$1,
                            body: _plan[i].$2,
                            first: i == 0,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  NeerButton.alt(
                    label: 'আমার প্যাকেজ দেখুন',
                    onPressed: () => context.go(Routes.subscribe),
                  ),
                  const SizedBox(height: 9),
                  NeerButton.ghost(
                    label: 'আগে ড্যাশবোর্ড দেখি',
                    onPressed: () => context.go(Routes.home),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.number,
    required this.title,
    required this.body,
    required this.first,
  });

  final int number;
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
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  Bn.of(number),
                  style: AppTypography.body(
                    size: 13,
                    weight: FontWeight.w700,
                    color: AppColors.pine,
                  ),
                ),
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
                    const SizedBox(height: 1),
                    Text(
                      body,
                      style: AppTypography.body(
                        size: 12.5,
                        color: AppColors.inkSoft,
                        height: 1.5,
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
