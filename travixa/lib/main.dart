import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_router.dart';
import 'core/config/env_config.dart';
import 'core/config/firebase_options.dart';
import 'core/constants/app_constants.dart';
import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await EnvConfig.load();
  await setupServiceLocator();

  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    // In local development without `flutterfire configure` run yet, this
    // will fail — we log and continue so the rest of the app (planner,
    // weather, hotels, offline features) remains usable while Firebase
    // is being set up. Auth-dependent screens will surface a clear error
    // instead of a crash.
    debugPrint('Firebase initialization skipped/failed: $e');
  }

  runApp(const ProviderScope(child: TravixaApp()));
}

class TravixaApp extends ConsumerWidget {
  const TravixaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
