import 'package:flutter/material.dart';

import '../core/theme/app_typography.dart';

/// `.eyebrow` — tiny uppercase sage section label.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: AppTypography.eyebrow);
}

/// `h2.title` — serif (Tiro Bangla) screen title.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTypography.screenTitle);
}

/// `.muted` — soft secondary body text.
class MutedText extends StatelessWidget {
  const MutedText(this.text, {super.key, this.align, this.size});
  final String text;
  final TextAlign? align;
  final double? size;

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: align,
        style: size == null
            ? AppTypography.muted
            : AppTypography.muted.copyWith(fontSize: size),
      );
}
