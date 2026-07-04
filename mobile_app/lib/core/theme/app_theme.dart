import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Assembles the global [ThemeData] from the design tokens.
abstract final class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: const ColorScheme.light(
        primary: AppColors.pine,
        onPrimary: AppColors.onDark,
        secondary: AppColors.apricot,
        onSecondary: AppColors.apricotInk,
        surface: AppColors.white,
        onSurface: AppColors.ink,
        outline: AppColors.line,
        error: AppColors.callEnd,
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.hindSiliguriTextTheme(base.textTheme).apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.pineDeep,
      ),
      splashColor: AppColors.sageSoft.withValues(alpha: 0.4),
      highlightColor: Colors.transparent,
      dividerColor: AppColors.line,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.pineDeep),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.pineDeep,
        contentTextStyle: TextStyle(color: AppColors.onDark),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
