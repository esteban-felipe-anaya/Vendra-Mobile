import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/api_client.dart';

/// Shared Dio API client.
final apiProvider = Provider<ApiClient>((ref) => ApiClient());

/// Emits on every auth change (sign in/out, token refresh).
final authChangesProvider = StreamProvider<AuthState>(
  (ref) => Supabase.instance.client.auth.onAuthStateChange,
);

/// Current session (null = signed out).
final sessionProvider = Provider<Session?>((ref) {
  ref.watch(authChangesProvider);
  return Supabase.instance.client.auth.currentSession;
});

/// Primary role from the JWT app_metadata (customer | shop | courier | admin).
final roleProvider = Provider<String?>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) return null;
  final role = session.user.appMetadata['role'];
  return role is String ? role : 'customer';
});
