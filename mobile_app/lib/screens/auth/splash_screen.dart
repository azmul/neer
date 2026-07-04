import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../widgets/widgets.dart';

/// Shown briefly on launch while the persisted session is restored; the router
/// redirect moves on to login or the app once auth state resolves.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.cream,
      body: Center(child: NeerLoader()),
    );
  }
}
