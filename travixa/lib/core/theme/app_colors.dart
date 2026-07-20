import 'package:flutter/material.dart';

/// Travixa color system.
///
/// Design direction: a premium "night-travel" palette — deep teal/charcoal
/// surfaces with a warm gold accent for primary actions. This pairing gives
/// strong WCAG-friendly contrast (gold-on-dark and dark-on-gold both pass
/// AA for body text) while feeling distinct from generic blue travel apps.
class AppColors {
  const AppColors._();

  // ---- Brand ----
  static const Color primaryGold = Color(0xFFF5A623);
  static const Color primaryGoldDark = Color(0xFFD98C12);
  static const Color primaryGoldLight = Color(0xFFFFC96B);

  static const Color deepTeal = Color(0xFF0D1B1E);
  static const Color surfaceTeal = Color(0xFF13282C);
  static const Color cardTeal = Color(0xFF1B3438);
  static const Color borderTeal = Color(0xFF2A4448);

  // ---- Light mode ----
  static const Color lightBackground = Color(0xFFF7F5F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFDFBF6);
  static const Color lightBorder = Color(0xFFE7E2D6);

  // ---- Text ----
  static const Color textPrimaryDark = Color(0xFFF3F1EC);
  static const Color textSecondaryDark = Color(0xFFAFC2C4);
  static const Color textPrimaryLight = Color(0xFF1B2426);
  static const Color textSecondaryLight = Color(0xFF64716F);

  // ---- Semantic ----
  static const Color success = Color(0xFF4CAF7D);
  static const Color warning = Color(0xFFF5A623);
  static const Color error = Color(0xFFE2574C);
  static const Color info = Color(0xFF54C0CC);

  // ---- Gradients ----
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0D1B1E), Color(0xFF1F4F59)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFF5A623), Color(0xFFFFC96B)],
  );

  static const LinearGradient glassOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00000000), Color(0xCC0D1B1E)],
  );
}
