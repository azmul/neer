import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:neer/core/router/route_names.dart';
import 'package:neer/core/theme/theme.dart';
import 'package:neer/core/utils/bengali_numbers.dart';
import 'package:neer/providers/auth_provider.dart';
import 'package:neer/providers/data_providers.dart';
import 'package:neer/widgets/widgets.dart';

/// Profile + settings. Full-bleed pine gradient header, then a padded list of
/// the active package summary and toggleable settings rows.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return Scaffold(
      body: SingleChildScrollView(
        child: AsyncValueView(
          value: profile,
          data: (profile) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GradientHeader(
                alignment: Alignment.center,
                padding: EdgeInsets.fromLTRB(
                  22,
                  MediaQuery.of(context).padding.top + 28,
                  22,
                  24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 74,
                      height: 74,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.apricotSoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Text('🌱', style: TextStyle(fontSize: 34)),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'আপনার অ্যাকাউন্ট',
                      style: AppTypography.display(
                        size: 21,
                        color: AppColors.onDark,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      profile.anonId,
                      style: AppTypography.body(
                        size: 12,
                        color: AppColors.onDarkSoft,
                        weight: FontWeight.w300,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('আমার প্যাকেজ'),
                    const SizedBox(height: 8),
                    Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      child: NeerCard(
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.apricotSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                '🌿',
                                style: TextStyle(fontSize: 20),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.activePackage,
                                    style: AppTypography.body(
                                      size: 14,
                                      weight: FontWeight.w600,
                                      color: AppColors.pineDeep,
                                    ),
                                  ),
                                  Text(
                                    '${Bn.of(profile.daysLeft)} দিন বাকি · '
                                    '${profile.packagePrice}',
                                    style: AppTypography.body(
                                      size: 12,
                                      color: AppColors.inkSoft,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SectionLabel('সেটিংস'),
                    const SizedBox(height: 8),
                    _SetRow(
                      emoji: '🌱',
                      title: 'দৈনিক চেক-ইন',
                      subtitle: 'আজ কেমন আছেন — মন ও উপসর্গ',
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AppColors.inkSoft,
                      ),
                      onTap: () => context.push(Routes.checkin),
                    ),
                    _SetRow(
                      emoji: '🔒',
                      title: 'গোপনীয়তা ও নিরাপত্তা',
                      subtitle: 'এনক্রিপশন, অ্যাপ লক',
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AppColors.inkSoft,
                      ),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('গোপনীয়তা সেটিংস শীঘ্রই আসছে'),
                          ),
                        );
                      },
                    ),
                    const _ReminderRow(),
                    _SetRow(
                      emoji: '👥',
                      title: 'সঙ্গীকে যুক্ত করুন',
                      subtitle: 'স্বামী/স্ত্রীকে যাত্রায় আনুন',
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AppColors.inkSoft,
                      ),
                      onTap: () => context.push(Routes.partner),
                    ),
                    _SetRow(
                      emoji: '💬',
                      title: 'সাহায্য ও সাপোর্ট',
                      subtitle: 'যেকোনো সময় আমরা আছি',
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AppColors.inkSoft,
                      ),
                      onTap: () => context.go(Routes.chat),
                    ),
                    const SizedBox(height: 12),
                    NeerButton.ghost(
                      label: 'লগআউট',
                      onPressed: () =>
                          ref.read(authControllerProvider.notifier).logout(),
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

/// One settings list item: emoji tile, title + subtitle, and a trailing widget
/// (chevron or toggle). Optionally tappable.
class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 17)),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.body(
                    size: 13.5,
                    weight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTypography.body(
                    size: 11.5,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );

    if (onTap == null) return content;
    return TapScale(onTap: onTap, child: content);
  }
}

/// The reminder settings row — owns a local toggle state defaulting to on.
class _ReminderRow extends StatefulWidget {
  const _ReminderRow();

  @override
  State<_ReminderRow> createState() => _ReminderRowState();
}

class _ReminderRowState extends State<_ReminderRow> {
  bool _on = true;

  @override
  Widget build(BuildContext context) {
    return _SetRow(
      emoji: '🔔',
      title: 'রিমাইন্ডার',
      subtitle: 'অ্যাপয়েন্টমেন্ট ও ওষুধ',
      trailing: NeerToggle(
        value: _on,
        onChanged: (v) => setState(() => _on = v),
      ),
    );
  }
}
