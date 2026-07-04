import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:neer/core/router/route_names.dart';
import 'package:neer/core/theme/theme.dart';
import 'package:neer/models/models.dart';
import 'package:neer/providers/data_providers.dart';
import 'package:neer/widgets/widgets.dart';

class LearnScreen extends ConsumerWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(articlesProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('জানুন'),
              const SizedBox(height: 6),
              const ScreenTitle('সৎ, সহজ তথ্য'),
              const SizedBox(height: 4),
              const MutedText('লজ্জা নয় — জানাই প্রথম পদক্ষেপ।'),
              const SizedBox(height: 16),
              AsyncValueView<List<Article>>(
                value: articles,
                data: (arts) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < arts.length; i++)
                      FadeSlideIn(
                        delay: Duration(milliseconds: 70 * i),
                        child: _LearnCard(article: arts[i]),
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

class _LearnCard extends StatelessWidget {
  const _LearnCard({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: InkWell(
        onTap: () => context.push('${Routes.article}?id=${article.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 96,
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              alignment: Alignment.bottomLeft,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: article.gradient,
                ),
              ),
              child: Text(
                article.bannerHook,
                style: AppTypography.body(
                  size: 14,
                  weight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.tag.toUpperCase(),
                    style: AppTypography.body(
                      size: 10.5,
                      weight: FontWeight.w700,
                      color: AppColors.sage,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    article.title,
                    style: AppTypography.display(
                      size: 16,
                      color: AppColors.pineDeep,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    article.excerpt,
                    style: AppTypography.body(
                      size: 12,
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
    );
  }
}
