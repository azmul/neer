import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:neer/core/router/route_names.dart';
import 'package:neer/core/theme/theme.dart';
import 'package:neer/core/utils/bengali_numbers.dart';
import 'package:neer/models/models.dart';
import 'package:neer/providers/data_providers.dart';
import 'package:neer/providers/tests_provider.dart';
import 'package:neer/widgets/widgets.dart';

class TestsScreen extends ConsumerWidget {
  const TestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final testsList = ref.watch(testsListProvider);
    final ts = ref.watch(testsProvider);
    final tn = ref.read(testsProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('টেস্ট'),
              const SizedBox(height: 6),
              const ScreenTitle('ডাক্তারের পরামর্শকৃত টেস্ট'),
              const SizedBox(height: 4),
              const MutedText(
                'ডা. ফারহানা এই টেস্টগুলো করতে বলেছেন। লজ্জার কিছু নেই — ঘরে বসেই নমুনা দেওয়া যায়।',
              ),
              const SizedBox(height: 16),
              AsyncValueView(
                value: testsList,
                data: (tests) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < tests.length; i++)
                      FadeSlideIn(
                        delay: Duration(milliseconds: 60 * i),
                        child: _TestCard(
                          test: tests[i],
                          selected: ts.isSelected(tests[i].id),
                          onTap: () => tn.toggle(tests[i].id),
                        ),
                      ),
                    _HomeCollectionRow(
                      value: ts.homeCollection,
                      onChanged: (_) => tn.toggleHomeCollection(),
                    ),
                    const SizedBox(height: 8),
                    PaymentRow(
                      label: 'মোট (${Bn.of(ts.count)}টি নির্বাচিত)',
                      amount: ts.total(tests),
                      methods: const [PaymentMethod.bkash],
                    ),
                    const SizedBox(height: 14),
                    NeerButton(
                      label: 'সময় নির্ধারণ করুন',
                      onPressed:
                          ts.count > 0 ? () => context.go(Routes.chat) : null,
                    ),
                    const SizedBox(height: 10),
                    const MutedText(
                      'রিপোর্ট সরাসরি আপনার অ্যাপে আসবে · শুধু আপনি ও ডাক্তার দেখবেন',
                      align: TextAlign.center,
                      size: 11.5,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TestCard extends StatelessWidget {
  const _TestCard({
    required this.test,
    required this.selected,
    required this.onTap,
  });

  final LabTest test;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF2F7F4) : AppColors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? AppColors.pine : AppColors.line,
            width: 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Checkbox(selected: selected),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    test.title,
                    style: AppTypography.body(
                      size: 14,
                      weight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    test.description,
                    style: AppTypography.body(
                      size: 12,
                      color: AppColors.inkSoft,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              Bn.taka(test.price),
              style: AppTypography.body(
                size: 13,
                weight: FontWeight.w700,
                color: AppColors.pine,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Checkbox extends StatelessWidget {
  const _Checkbox({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? AppColors.pine : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: selected ? AppColors.pine : AppColors.sage,
          width: selected ? 1 : 2,
        ),
      ),
      child: selected
          ? const Text(
              '✓',
              style: TextStyle(color: AppColors.white, fontSize: 13),
            )
          : null,
    );
  }
}

class _HomeCollectionRow extends StatelessWidget {
  const _HomeCollectionRow({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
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
            child: const Text('🏠', style: TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'হোম স্যাম্পল কালেকশন',
                  style: AppTypography.body(
                    size: 13.5,
                    weight: FontWeight.w600,
                    color: AppColors.pineDeep,
                  ),
                ),
                Text(
                  'একজন প্রশিক্ষিত টেকনিশিয়ান বাসায় আসবেন',
                  style: AppTypography.body(
                    size: 11.5,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          NeerToggle(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
