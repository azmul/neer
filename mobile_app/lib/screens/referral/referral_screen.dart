import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:neer/core/theme/theme.dart';
import 'package:neer/models/models.dart';
import 'package:neer/providers/data_providers.dart';
import 'package:neer/widgets/widgets.dart';

class ReferralScreen extends ConsumerWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clinics = ref.watch(clinicsProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('রেফারেল'),
              const SizedBox(height: 6),
              const ScreenTitle('যাচাই করা ক্লিনিক'),
              const SizedBox(height: 14),
              AsyncValueView(
                value: clinics,
                data: (r) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReassureBanner(
                      warm: true,
                      emoji: '🤝',
                      text: r.transparency,
                    ),
                    const SizedBox(height: 14),
                    for (var i = 0; i < r.clinics.length; i++)
                      FadeSlideIn(
                        delay: Duration(milliseconds: 70 * i),
                        child: _ClinicCard(clinic: r.clinics[i]),
                      ),
                    const _CoordinatorCard(),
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

class _ClinicCard extends StatelessWidget {
  const _ClinicCard({required this.clinic});

  final Clinic clinic;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  clinic.emoji,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clinic.name,
                      style: AppTypography.body(
                        size: 14.5,
                        weight: FontWeight.w600,
                        color: AppColors.pineDeep,
                      ),
                    ),
                    Text(
                      clinic.location,
                      style: AppTypography.body(
                        size: 12,
                        color: AppColors.inkSoft,
                      ),
                    ),
                    if (clinic.verified) ...[
                      const SizedBox(height: 2),
                      Text(
                        '✓ নীড়-যাচাইকৃত',
                        style: AppTypography.body(
                          size: 10.5,
                          weight: FontWeight.w700,
                          color: AppColors.sage,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final fact in clinic.facts) _FactChip(fact: fact),
            ],
          ),
        ],
      ),
    );
  }
}

class _FactChip extends StatelessWidget {
  const _FactChip({required this.fact});

  final ClinicFact fact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: fact.value == null
          ? Text(
              fact.label,
              style: AppTypography.body(
                size: 11,
                weight: FontWeight.w600,
                color: AppColors.inkSoft,
              ),
            )
          : Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${fact.label} ',
                    style: AppTypography.body(
                      size: 11,
                      weight: FontWeight.w600,
                      color: AppColors.inkSoft,
                    ),
                  ),
                  TextSpan(
                    text: fact.value!,
                    style: AppTypography.body(
                      size: 11,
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

class _CoordinatorCard extends StatelessWidget {
  const _CoordinatorCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      child: NeerCard(
        color: AppColors.sageSoft,
        borderColor: AppColors.sageSoft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'আপনার কোঅর্ডিনেটর সঙ্গে যাবেন',
              style: AppTypography.body(
                size: 13.5,
                weight: FontWeight.w700,
                color: AppColors.pine,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'খরচ, সফলতার হার আর কী আশা করবেন — সব আমরা আগে বুঝিয়ে দেব। আপনি একা যাবেন না।',
              style: AppTypography.body(
                size: 12.5,
                color: AppColors.inkSoft,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
