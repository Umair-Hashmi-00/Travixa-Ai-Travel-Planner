import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Centralized typography scale for Travixa, built on Poppins.
/// Using a single family across weights keeps the UI feeling premium
/// and consistent, per the design requirements ("beautiful typography").
class AppTypography {
  const AppTypography._();

  static const String fontFamily = 'Poppins';

  static TextTheme darkTextTheme = TextTheme(
    displayLarge: _base(32, FontWeight.w700, AppColors.textPrimaryDark),
    displayMedium: _base(28, FontWeight.w700, AppColors.textPrimaryDark),
    headlineLarge: _base(24, FontWeight.w600, AppColors.textPrimaryDark),
    headlineMedium: _base(20, FontWeight.w600, AppColors.textPrimaryDark),
    titleLarge: _base(18, FontWeight.w600, AppColors.textPrimaryDark),
    titleMedium: _base(16, FontWeight.w500, AppColors.textPrimaryDark),
    bodyLarge: _base(16, FontWeight.w400, AppColors.textPrimaryDark),
    bodyMedium: _base(14, FontWeight.w400, AppColors.textSecondaryDark),
    bodySmall: _base(12, FontWeight.w400, AppColors.textSecondaryDark),
    labelLarge: _base(14, FontWeight.w600, AppColors.textPrimaryDark),
  );

  static TextTheme lightTextTheme = TextTheme(
    displayLarge: _base(32, FontWeight.w700, AppColors.textPrimaryLight),
    displayMedium: _base(28, FontWeight.w700, AppColors.textPrimaryLight),
    headlineLarge: _base(24, FontWeight.w600, AppColors.textPrimaryLight),
    headlineMedium: _base(20, FontWeight.w600, AppColors.textPrimaryLight),
    titleLarge: _base(18, FontWeight.w600, AppColors.textPrimaryLight),
    titleMedium: _base(16, FontWeight.w500, AppColors.textPrimaryLight),
    bodyLarge: _base(16, FontWeight.w400, AppColors.textPrimaryLight),
    bodyMedium: _base(14, FontWeight.w400, AppColors.textSecondaryLight),
    bodySmall: _base(12, FontWeight.w400, AppColors.textSecondaryLight),
    labelLarge: _base(14, FontWeight.w600, AppColors.textPrimaryLight),
  );

  static TextStyle _base(double size, FontWeight weight, Color color) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.35,
    );
  }
}
