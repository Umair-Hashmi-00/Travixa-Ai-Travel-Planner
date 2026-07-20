import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_header.dart';
import '../widgets/social_sign_in_row.dart';

/// Login screen — night-sky gradient hero with the Travixa wordmark,
/// mirroring the reference "camp under the stars" travel-app login
/// (moon glow, dark gradient, floating card-style inputs) but re-themed
/// to the deep-teal/gold Travixa palette instead of purple.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authControllerProvider.notifier)
        .signIn(_emailController.text.trim(), _passwordController.text);
    if (ok && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    ref.listen(authControllerProvider, (previous, next) {
      next.whenOrNull(
        error: (err, _) => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(err.toString()), backgroundColor: AppColors.error)),
      );
    });

    return Scaffold(
      body: Stack(
        children: [
          // ---- Night-sky hero background ----
          Container(
            decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          ),
          Positioned(
            top: 90,
            right: 40,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryGold.withValues(alpha: 0.15),
                boxShadow: [
                  BoxShadow(color: AppColors.primaryGold.withValues(alpha: 0.25), blurRadius: 60, spreadRadius: 20),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 900.ms),
          ..._buildStars(),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 48),
                    const AuthHeader(
                      title: 'Welcome back, explorer',
                      subtitle: 'Sign in to keep planning your next adventure with Travixa.',
                    ),
                    const SizedBox(height: 40),
                    AppTextField(
                      label: 'Email',
                      controller: _emailController,
                      prefixIcon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                    ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.15, end: 0),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Password',
                      controller: _passwordController,
                      obscureText: true,
                      prefixIcon: Icons.lock_outline_rounded,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (v) => (v == null || v.length < 6) ? 'Minimum 6 characters' : null,
                    ).animate().fadeIn(delay: 220.ms).slideY(begin: 0.15, end: 0),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.push('/forgot-password'),
                        child: const Text('Forgot Password?'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    PrimaryButton(
                      label: 'Sign In',
                      isLoading: authState.isLoading,
                      onPressed: _submit,
                    ).animate().fadeIn(delay: 280.ms),
                    const SizedBox(height: 28),
                    SocialSignInRow(
                      onGoogle: () async {
                        final ok = await ref.read(authControllerProvider.notifier).signInWithGoogle();
                        if (ok && context.mounted) context.go('/home');
                      },
                      onApple: () async {
                        final ok = await ref.read(authControllerProvider.notifier).signInWithApple();
                        if (ok && context.mounted) context.go('/home');
                      },
                      onGuest: () async {
                        final ok = await ref.read(authControllerProvider.notifier).continueAsGuest();
                        if (ok && context.mounted) context.go('/home');
                      },
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Don't have an account?", style: Theme.of(context).textTheme.bodyMedium),
                          TextButton(
                            onPressed: () => context.push('/register'),
                            child: const Text('Sign Up'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildStars() {
    const positions = [
      Offset(40, 70),
      Offset(120, 140),
      Offset(300, 60),
      Offset(250, 180),
      Offset(60, 220),
    ];
    return positions
        .map(
          (p) => Positioned(
            left: p.dx,
            top: p.dy,
            child: Container(
              width: 3,
              height: 3,
              decoration: const BoxDecoration(color: Colors.white70, shape: BoxShape.circle),
            ),
          ),
        )
        .toList();
  }
}
