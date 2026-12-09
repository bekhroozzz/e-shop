import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await _wipeKeychainOnFirstLaunch();
  final session = ApiSession();
  await session.restoreCity();
  runApp(
    ProviderScope(
      overrides: [apiSessionProvider.overrideWithValue(session)],
      child: const MainApp(),
    ),
  );
}

/// The iOS Keychain survives app deletion, unlike SharedPreferences.
Future<void> _wipeKeychainOnFirstLaunch() async {
  try {
    final prefs = SharedPreferencesAsync();
    if (await prefs.getBool(_installedKey) ?? false) return;
    await secureStorage.deleteAll();
    await prefs.setBool(_installedKey, true);
  } catch (_) {}
}

const _installedKey = 'installed';

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(sessionUserProvider);
    return MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: appRouter,
      // Root routes without a Scaffold would draw text with a yellow underline.
      builder: (context, child) =>
          Material(color: AppColors.backgroundBase, child: child),
    );
  }
}
