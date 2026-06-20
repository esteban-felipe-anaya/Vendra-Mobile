import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../../widgets/logo.dart';

/// Shown when SUPABASE_URL / SUPABASE_ANON_KEY aren't supplied via --dart-define-from-file.
class NotConfiguredApp extends StatelessWidget {
  const NotConfiguredApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const VendraMark(size: 64),
                const SizedBox(height: 24),
                Text('Configuration needed',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 12),
                const Text(
                  'Copy env.example.json to env.json with your Supabase URL + anon key, '
                  'then run:\n\nflutter run --dart-define-from-file=env.json',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: VendraTokens.n500, height: 1.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
