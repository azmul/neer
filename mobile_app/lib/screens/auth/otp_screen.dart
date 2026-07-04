import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import '../../core/theme/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/widgets.dart';

/// OTP entry — the second step of login. [phone] is who we're verifying;
/// [devCode] (when present) is the dev-mode code echoed by the backend.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.phone, this.devCode});

  final String phone;
  final String? devCode;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  late final TextEditingController _code =
      TextEditingController(text: widget.devCode ?? '');
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _code.text.trim();
    if (code.isEmpty) {
      setState(() => _error = 'কোড দিন');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .verifyOtp(widget.phone, code);
      // The router redirect takes over once auth state flips to authenticated.
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'কোড ঠিক নয় বা মেয়াদ শেষ। আবার চেষ্টা করুন।');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GradientHeader(
              roundedBottom: true,
              padding: EdgeInsets.fromLTRB(
                26,
                MediaQuery.of(context).padding.top + 56,
                26,
                40,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('কোড যাচাই',
                      style: AppTypography.display(
                          size: 26, color: AppColors.white,),),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.phone}-এ পাঠানো ৬-সংখ্যার কোডটি দিন।',
                    style: AppTypography.body(
                        size: 14, color: AppColors.onDark, height: 1.6,),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionLabel('ওটিপি'),
                  const SizedBox(height: 6),
                  const ScreenTitle('যাচাই কোড'),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _code,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    style: AppTypography.body(
                        size: 22, weight: FontWeight.w700, letterSpacing: 8,),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: '••••••',
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.input),
                        borderSide:
                            const BorderSide(color: AppColors.line, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.input),
                        borderSide:
                            const BorderSide(color: AppColors.pine, width: 1.5),
                      ),
                    ),
                    onSubmitted: (_) => _verify(),
                  ),
                  if (widget.devCode != null) ...[
                    const SizedBox(height: 4),
                    Text('ডেভ কোড: ${widget.devCode}',
                        style: AppTypography.body(
                            size: 12, color: AppColors.sage,),),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!,
                        style: AppTypography.body(
                            size: 12.5, color: AppColors.callEnd,),),
                  ],
                  const SizedBox(height: 16),
                  NeerButton(
                    label: _busy ? 'যাচাই হচ্ছে…' : 'নিশ্চিত করুন',
                    onPressed: _busy ? null : _verify,
                  ),
                  const SizedBox(height: 10),
                  NeerButton.ghost(
                    label: 'নম্বর বদলান',
                    onPressed: _busy ? null : () => context.go(Routes.login),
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
