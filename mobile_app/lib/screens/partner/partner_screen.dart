import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:neer/core/router/route_names.dart';
import 'package:neer/core/theme/theme.dart';
import 'package:neer/widgets/widgets.dart';

/// Partner invite — a full-screen overlay that lets the user share a private
/// code so their partner can join the same care journey.
class PartnerScreen extends StatelessWidget {
  const PartnerScreen({super.key});

  static const _inviteCode = 'N-৪৮২১৯';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GradientHeader(
              alignment: Alignment.center,
              padding: EdgeInsets.fromLTRB(
                24,
                MediaQuery.of(context).padding.top + 30,
                24,
                30,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text('👫', style: TextStyle(fontSize: 46)),
                  const SizedBox(height: 8),
                  Text(
                    'সঙ্গীকে যুক্ত করুন',
                    style: AppTypography.display(
                      size: 23,
                      color: AppColors.onDark,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'বন্ধ্যাত্ব দুজনের যাত্রা। সঙ্গীকে যুক্ত করলে দুজনেই একই তথ্য, একই কেয়ার-টিম পাবেন — কেউ একা বোঝা বইবেন না।',
                    style: AppTypography.body(
                      size: 13,
                      color: AppColors.onDarkSoft,
                      weight: FontWeight.w300,
                      height: 1.7,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      border: Border.all(color: AppColors.sage, width: 1.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'এই গোপন কোডটি আপনার সঙ্গীকে দিন',
                          style: AppTypography.body(
                            size: 11.5,
                            color: AppColors.inkSoft,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _inviteCode,
                          style: AppTypography.display(
                            size: 26,
                            color: AppColors.pineDeep,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'কোডটি শুধু আপনাদের দুজনের মধ্যেই কাজ করবে',
                          style: AppTypography.body(
                            size: 11.5,
                            color: AppColors.inkSoft,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: const [
                      Expanded(
                        child: _ShareButton(emoji: '💬', label: 'হোয়াটসঅ্যাপ'),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _ShareButton(emoji: '✉️', label: 'মেসেজ'),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _ShareButton(emoji: '🔗', label: 'লিংক কপি'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const ReassureBanner(
                    emoji: '🔒',
                    text:
                        'সঙ্গী যুক্ত হলেও আপনার ব্যক্তিগত কাউন্সেলিং চ্যাট আলাদা ও গোপন থাকবে।',
                  ),
                  const SizedBox(height: 16),
                  NeerButton.ghost(
                    label: 'পরে করব',
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(Routes.profile),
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

/// One of the three share affordances in the invite card (WhatsApp, message,
/// copy link). Mock-only — taps surface a demo snackbar.
class _ShareButton extends StatelessWidget {
  const _ShareButton({required this.emoji, required this.label});

  final String emoji;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TapScale(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ডেমো — শেয়ার মক')),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 21)),
            const SizedBox(height: 5),
            Text(
              label,
              style: AppTypography.body(
                size: 11.5,
                weight: FontWeight.w600,
                color: AppColors.pine,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
