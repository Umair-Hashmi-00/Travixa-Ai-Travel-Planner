import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Travixa wordmark + contextual title/subtitle, reused across login,
/// register, and forgot-password screens for visual consistency.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.flight_takeoff_rounded, color: AppColors.deepTeal, size: 22),
            ),
            const SizedBox(width: 10),
            Text(
              'Travixa',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          title,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondaryDark),
        ),
      ],
    );
  }
}
