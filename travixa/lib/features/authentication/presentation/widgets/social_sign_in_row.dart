import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// "Or continue with" divider + Google / Apple / Guest buttons, matching
/// the layout seen across the reference onboarding/auth mockups.
class SocialSignInRow extends StatelessWidget {
  const SocialSignInRow({
    super.key,
    required this.onGoogle,
    required this.onApple,
    required this.onGuest,
  });

  final VoidCallback onGoogle;
  final VoidCallback onApple;
  final VoidCallback onGuest;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.borderTeal)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('or continue with', style: Theme.of(context).textTheme.bodySmall),
            ),
            const Expanded(child: Divider(color: AppColors.borderTeal)),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _SocialButton(icon: Icons.g_mobiledata_rounded, onTap: onGoogle, label: 'Google')),
            const SizedBox(width: 14),
            Expanded(child: _SocialButton(icon: Icons.apple_rounded, onTap: onApple, label: 'Apple')),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onGuest,
            icon: const Icon(Icons.explore_outlined, size: 18),
            label: const Text('Continue as Guest'),
          ),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.icon, required this.onTap, required this.label});

  final IconData icon;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
    );
  }
}
