import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authRepositoryProvider).currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.cardTeal,
                backgroundImage: user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null,
                child: user?.photoUrl == null ? const Icon(Icons.person_outline_rounded, size: 32) : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.isGuest == true ? 'Guest User' : (user?.displayName ?? 'Traveler'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (user?.isGuest != true) Text(user?.email ?? '', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          _ProfileTile(icon: Icons.edit_outlined, label: 'Edit Profile', onTap: () {}),
          _ProfileTile(icon: Icons.language_outlined, label: 'Language', onTap: () {}),
          _ProfileTile(icon: Icons.attach_money_rounded, label: 'Currency', onTap: () {}),
          _ProfileTile(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () {}),
          _ProfileTile(icon: Icons.dark_mode_outlined, label: 'Theme', onTap: () => context.push('/settings')),
          _ProfileTile(icon: Icons.favorite_border_rounded, label: 'Favorites', onTap: () => context.push('/favorites')),
          _ProfileTile(icon: Icons.receipt_long_outlined, label: 'Expense Tracker', onTap: () => context.push('/expenses')),
          _ProfileTile(icon: Icons.emergency_outlined, label: 'Emergency', onTap: () => context.push('/emergency')),
          _ProfileTile(icon: Icons.settings_outlined, label: 'Settings', onTap: () => context.push('/settings')),
          const SizedBox(height: 12),
          _ProfileTile(
            icon: Icons.logout_rounded,
            label: 'Logout',
            color: AppColors.error,
            onTap: () async {
              await ref.read(authControllerProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({required this.icon, required this.label, required this.onTap, this.color});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color ?? AppColors.textSecondaryDark),
      title: Text(label, style: TextStyle(color: color)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );
  }
}
