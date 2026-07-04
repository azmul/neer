import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import '../../core/theme/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/widgets.dart';

/// Phone-number entry — the first step of OTP login.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final phone = _phone.text.trim();
    if (phone.isEmpty) {
      setState(() => _error = 'ফোন নম্বর দিন');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final devCode =
          await ref.read(authControllerProvider.notifier).requestOtp(phone);
      if (!mounted) return;
      context.go('${Routes.verifyOtp}?phone=${Uri.encodeComponent(phone)}'
          '${devCode != null ? '&dev=$devCode' : ''}');
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'কোড পাঠানো যায়নি। আবার চেষ্টা করুন।');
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
                  Text('নীড়',
                      style: AppTypography.display(
                          size: 30, color: AppColors.white,),),
                  const SizedBox(height: 8),
                  Text(
                    'গোপনে, আপনার পাশে। শুরু করতে আপনার ফোন নম্বর দিন।',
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
                  const SectionLabel('লগইন'),
                  const SizedBox(height: 6),
                  const ScreenTitle('আপনার ফোন নম্বর'),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                    ],
                    decoration: InputDecoration(
                      hintText: '+8801XXXXXXXXX',
                      prefixIcon: const Icon(Icons.phone_outlined),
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
                    onSubmitted: (_) => _sendCode(),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!,
                        style: AppTypography.body(
                            size: 12.5, color: AppColors.callEnd,),),
                  ],
                  const SizedBox(height: 16),
                  NeerButton(
                    label: _busy ? 'পাঠানো হচ্ছে…' : 'কোড পাঠান',
                    onPressed: _busy ? null : _sendCode,
                  ),
                  const SizedBox(height: 12),
                  const ReassureBanner(
                    emoji: '🤍',
                    text: 'আপনার নম্বর গোপন থাকবে। কোনো পাসওয়ার্ড লাগবে না।',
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
