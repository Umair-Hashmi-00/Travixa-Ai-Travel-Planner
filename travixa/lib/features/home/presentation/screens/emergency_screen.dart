import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';

/// Emergency numbers screen. Contact list is stored as static in-app data
/// (not fetched over network) precisely so it works offline exactly when
/// it's needed most.
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  static const _contacts = [
    (label: 'Local Police', number: '911', icon: Icons.local_police_outlined),
    (label: 'Ambulance / Hospital', number: '911', icon: Icons.local_hospital_outlined),
    (label: 'Fire Department', number: '911', icon: Icons.local_fire_department_outlined),
    (label: 'Nearest Embassy', number: '+1-202-555-0100', icon: Icons.account_balance_outlined),
    (label: 'Travixa Support', number: '+1-800-555-0199', icon: Icons.support_agent_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.error),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This screen works offline. Numbers shown are examples — update them for your destination before you travel.',
                    style: TextStyle(color: AppColors.error, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ..._contacts.map(
            (c) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Icon(c.icon, color: AppColors.primaryGold),
                title: Text(c.label),
                subtitle: Text(c.number),
                trailing: const Icon(Icons.call_rounded),
                onTap: () => launchUrl(Uri.parse('tel:${c.number}')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
