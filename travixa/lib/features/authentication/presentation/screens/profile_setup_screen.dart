import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../providers/auth_provider.dart';

/// Final onboarding step for new accounts: profile photo + display name
/// confirmation, matching the "Account Setup" screen from the reference
/// travel-app mockups.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  XFile? _pickedImage;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authRepositoryProvider).currentUser;
    _nameController.text = user?.displayName ?? '';
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image != null) setState(() => _pickedImage = image);
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    await ref.read(authRepositoryProvider).updateProfile(displayName: _nameController.text.trim());
    setState(() => _saving = false);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepTeal,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Account Setup', style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white)),
              const SizedBox(height: 8),
              Text(
                'Finish your account setup by uploading a profile picture and confirming your name.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 40),
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 56,
                        backgroundColor: AppColors.cardTeal,
                        backgroundImage: _pickedImage != null ? FileImage(File(_pickedImage!.path)) : null,
                        child: _pickedImage == null
                            ? const Icon(Icons.person_outline_rounded, size: 48, color: AppColors.textSecondaryDark)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: AppColors.primaryGold, shape: BoxShape.circle),
                          child: const Icon(Icons.edit, size: 16, color: AppColors.deepTeal),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              AppTextField(
                label: 'Display Name',
                controller: _nameController,
                prefixIcon: Icons.badge_outlined,
              ),
              const Spacer(),
              PrimaryButton(label: 'Create Account', isLoading: _saving, onPressed: _finish),
            ],
          ),
        ),
      ),
    );
  }
}
