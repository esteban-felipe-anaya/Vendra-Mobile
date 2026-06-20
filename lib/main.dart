import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/env.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'screens/misc/not_configured_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Env.isConfigured) {
    // Run with: flutter run --dart-define-from-file=env.json
    runApp(const NotConfiguredApp());
    return;
  }

  await Supabase.initialize(
    url: Env.supabaseUrl,
    // The anon key IS the project's publishable key; named param kept for SDK compatibility.
    // ignore: deprecated_member_use
    anonKey: Env.supabaseAnonKey,
  );

  runApp(const ProviderScope(child: VendraApp()));
}

class VendraApp extends ConsumerWidget {
  const VendraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Vendra',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
