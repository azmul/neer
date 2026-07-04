import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/router/route_names.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/bengali_numbers.dart';
import '../../models/models.dart';
import '../../providers/data_providers.dart';
import '../../widgets/widgets.dart';

/// Subscription packages — a plain single-consult plan and the featured
/// 3-month journey package.
class SubscribeScreen extends ConsumerWidget {
  const SubscribeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topInset = MediaQuery.of(context).padding.top;
    final packages = ref.watch(packagesProvider);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GradientHeader(
              alignment: Alignment.center,
              padding: EdgeInsets.fromLTRB(22, topInset + 26, 22, 22),
              child: Column(
                children: [
                  Text(
                    'আপনার পথের সঙ্গী বেছে নিন',
                    textAlign: TextAlign.center,
                    style: AppTypography.display(
                      size: 23,
                      color: AppColors.onDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'একবারের পরামর্শ নয় — পুরো যাত্রায় পাশে থাকার ব্যবস্থা।',
                    textAlign: TextAlign.center,
                    style: AppTypography.body(
                      size: 13,
                      color: AppColors.onDarkSoft,
                      weight: FontWeight.w300,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
              child: AsyncValueView<List<Package>>(
                value: packages,
                data: (pkgs) => Column(
                  children: [
                    for (var i = 0; i < pkgs.length; i++)
                      FadeSlideIn(
                        delay: Duration(milliseconds: 80 * i),
                        child: _PackageCard(
                          package: pkgs[i],
                          onSelect: () => context.go(Routes.book),
                        ),
                      ),
                    const SizedBox(height: 4),
                    MutedText(
                      AppStrings.paymentNote,
                      align: TextAlign.center,
                      size: 11.5,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({required this.package, required this.onSelect});

  final Package package;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final featured = package.featured;

    return Padding(
      padding: const EdgeInsets.only(top: 11, bottom: 14),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: featured ? AppColors.apricot : AppColors.line,
                width: 1.5,
              ),
              boxShadow: featured ? AppShadows.featured : null,
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  package.name,
                  style: AppTypography.display(
                    size: 20,
                    color: AppColors.pineDeep,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      Bn.taka(package.price),
                      style: AppTypography.body(
                        size: 28,
                        weight: FontWeight.w700,
                        color: AppColors.pineDeep,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      package.period,
                      style: AppTypography.body(
                        size: 13,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                MutedText(package.description),
                const SizedBox(height: 12),
                for (final feature in package.features)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '✓',
                          style: AppTypography.body(
                            weight: FontWeight.w700,
                            color: AppColors.sage,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            feature,
                            style: AppTypography.body(
                              size: 13,
                              color: AppColors.ink,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                featured
                    ? NeerButton.alt(label: 'প্যাকেজ নিন', onPressed: onSelect)
                    : NeerButton.ghost(label: 'বেছে নিন', onPressed: onSelect),
              ],
            ),
          ),
          if (featured && package.badge != null)
            Positioned(
              top: -11,
              right: 18,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.apricot,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  package.badge!,
                  style: AppTypography.body(
                    size: 11,
                    weight: FontWeight.w700,
                    color: AppColors.apricotInk,
                    height: 1.1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
