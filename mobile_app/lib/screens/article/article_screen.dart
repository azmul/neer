import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:neer/core/router/route_names.dart';
import 'package:neer/core/theme/theme.dart';
import 'package:neer/models/models.dart';
import 'package:neer/providers/data_providers.dart';
import 'package:neer/widgets/widgets.dart';

/// Article reader — a full-screen overlay opened from the Learn list.
///
/// Resolves [articleId] against the fetched articles and renders a gradient
/// hero, the article body (headings + paragraphs), and a closing consult CTA.
class ArticleScreen extends ConsumerWidget {
  const ArticleScreen({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: AsyncValueView<List<Article>>(
        value: ref.watch(articlesProvider),
        data: (articles) => _ArticleBody(
          article: articles.firstWhere(
            (a) => a.id == articleId,
            orElse: () => articles.first,
          ),
        ),
      ),
    );
  }
}

/// Renders a resolved [Article] — hero, body blocks, and consult CTA.
class _ArticleBody extends StatelessWidget {
  const _ArticleBody({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.of(context).padding.top;

    return SingleChildScrollView(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Hero(article: article, topInset: topInset),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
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
                  for (final block in article.blocks)
                    Padding(
                      padding: EdgeInsets.only(top: block.isHeading ? 18 : 12),
                      child: Text(
                        block.text,
                        style: block.isHeading
                            ? AppTypography.display(
                                size: 18,
                                color: AppColors.pineDeep,
                              )
                            : AppTypography.body(
                                size: 14,
                                color: AppColors.ink,
                                height: 1.75,
                              ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  NeerCard(
                    color: AppColors.blush,
                    borderColor: AppColors.blush,
                    child: Column(
                      children: [
                        Text(
                          'এই বিষয়ে কথা বলতে চান? গোপনে, একজন বিশেষজ্ঞের সঙ্গে।',
                          textAlign: TextAlign.center,
                          style: AppTypography.body(
                            size: 13,
                            weight: FontWeight.w500,
                            color: AppColors.pineDeep,
                          ),
                        ),
                        const SizedBox(height: 10),
                        NeerButton.alt(
                          label: 'গোপন পরামর্শ নিন',
                          onPressed: () => context.go(Routes.book),
                        ),
                      ],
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

/// Full-bleed gradient hero with the article title and a back affordance.
class _Hero extends StatelessWidget {
  const _Hero({required this.article, required this.topInset});

  final Article article;
  final double topInset;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 150 + topInset,
          padding: EdgeInsets.fromLTRB(18, topInset + 18, 18, 18),
          alignment: Alignment.bottomLeft,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: article.gradient,
            ),
          ),
          child: Text(
            article.title,
            style: AppTypography.display(
              size: 23,
              color: AppColors.white,
              height: 1.35,
            ),
          ),
        ),
        Positioned(
          top: topInset + 14,
          left: 14,
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: Ink(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: InkWell(
                onTap: () =>
                    context.canPop() ? context.pop() : context.go(Routes.learn),
                child: const Center(
                  child: Text(
                    '←',
                    style: TextStyle(color: AppColors.white, fontSize: 18),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
