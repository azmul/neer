import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:neer/core/constants/app_strings.dart';
import 'package:neer/core/router/route_names.dart';
import 'package:neer/core/theme/theme.dart';
import 'package:neer/models/models.dart';
import 'package:neer/providers/data_providers.dart';
import 'package:neer/widgets/widgets.dart';

/// Digital e-prescription screen.
///
/// Plain padded layout (SafeArea). Reads [prescriptionProvider] and renders
/// the prescription as a single bordered card with a pine header, a doctor
/// line, a list of medications and a signature footer.
class PrescriptionScreen extends ConsumerWidget {
  const PrescriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rxValue = ref.watch(prescriptionProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('প্রেসক্রিপশন'),
              const SizedBox(height: 6),
              const ScreenTitle('আপনার ডিজিটাল প্রেসক্রিপশন'),
              const SizedBox(height: 10),
              AsyncValueView<Prescription>(
                value: rxValue,
                data: (rx) => _RxCard(rx: rx),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: NeerButton.ghost(
                      label: 'সেভ করুন',
                      onPressed: () => context.go(Routes.reports),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: NeerButton(
                      label: 'যাত্রায় ফিরুন',
                      onPressed: () => context.go(Routes.home),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RxCard extends StatelessWidget {
  const _RxCard({required this.rx});

  final Prescription rx;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RxHead(rx: rx),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DocLine(rx: rx),
                for (var i = 0; i < rx.medications.length; i++) ...[
                  if (i > 0) const Divider(color: AppColors.line, height: 1),
                  _MedRow(med: rx.medications[i]),
                ],
                const SizedBox(height: 14),
                const Divider(color: AppColors.line, height: 1),
                const SizedBox(height: 14),
                _SignRow(rx: rx),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RxHead extends StatelessWidget {
  const _RxHead({required this.rx});

  final Prescription rx;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.pine,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.apricot,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              AppStrings.brandMark,
              style: AppTypography.display(
                size: 20,
                color: AppColors.apricotInk,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rx.title,
                  style: AppTypography.body(
                    size: 14,
                    weight: FontWeight.w600,
                    color: AppColors.onDark,
                  ),
                ),
                Text(
                  '${rx.date} · কনসালটেশন ${rx.consultationNo}',
                  style: AppTypography.body(
                    size: 11,
                    color: AppColors.onDarkSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DocLine extends StatelessWidget {
  const _DocLine({required this.rx});

  final Prescription rx;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 11),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rx.doctorName,
            style: AppTypography.body(
              size: 13.5,
              weight: FontWeight.w600,
              color: AppColors.pineDeep,
            ),
          ),
          Text(
            rx.doctorCredentials,
            style: AppTypography.body(size: 12, color: AppColors.inkSoft),
          ),
          Text(
            rx.bmdcReg,
            style: AppTypography.body(size: 12, color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _MedRow extends StatelessWidget {
  const _MedRow({required this.med});

  final Medication med;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(med.emoji, style: const TextStyle(fontSize: 15)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  med.name,
                  style: AppTypography.body(
                    size: 13.5,
                    weight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  med.instructions,
                  style: AppTypography.body(
                    size: 11.5,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SignRow extends StatelessWidget {
  const _SignRow({required this.rx});

  final Prescription rx;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              rx.signature,
              style: AppTypography.display(
                size: 18,
                color: AppColors.pineDeep,
                style: FontStyle.italic,
              ),
            ),
            Text(
              'ডিজিটাল স্বাক্ষর · যাচাইকৃত',
              style: AppTypography.body(size: 10.5, color: AppColors.inkSoft),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'পরবর্তী কল',
              style: AppTypography.body(size: 10.5, color: AppColors.inkSoft),
            ),
            Text(
              rx.nextCall,
              style: AppTypography.body(
                size: 13,
                weight: FontWeight.w700,
                color: AppColors.pineDeep,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
