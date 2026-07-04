import 'dart:ui';

import 'package:json_annotation/json_annotation.dart';

import 'converters.dart';

part 'article.g.dart';

/// A block of article content — either a sub-heading or a paragraph.
@JsonSerializable()
class ArticleBlock {
  const ArticleBlock({required this.text, this.isHeading = false});

  final String text;
  final bool isHeading;

  factory ArticleBlock.fromJson(Map<String, dynamic> json) =>
      _$ArticleBlockFromJson(json);
  Map<String, dynamic> toJson() => _$ArticleBlockToJson(this);
}

/// An educational article (Learn → Article reader).
@JsonSerializable()
class Article {
  const Article({
    required this.id,
    required this.tag,
    required this.title,
    required this.bannerHook,
    required this.excerpt,
    required this.gradient,
    required this.blocks,
  });

  final String id;

  /// Category label, e.g. "শুরুর গাইড".
  final String tag;

  /// Hero/reader title (also the card's headline).
  final String title;

  /// Big emotive line painted on the Learn-card banner.
  final String bannerHook;

  /// One-line teaser on the Learn card.
  final String excerpt;

  /// Two-stop gradient for the hero/card banner (hex strings on the wire).
  @HexColorConverter()
  final List<Color> gradient;

  /// Ordered content blocks.
  final List<ArticleBlock> blocks;

  factory Article.fromJson(Map<String, dynamic> json) => _$ArticleFromJson(json);
  Map<String, dynamic> toJson() => _$ArticleToJson(this);
}
