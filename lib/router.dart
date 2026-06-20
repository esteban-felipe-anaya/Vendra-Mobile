import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';
import 'screens/customer/customer_shell.dart';
import 'screens/courier/courier_shell.dart';

/// Role-aware router. Signed-out → /login. Couriers land in courier mode, everyone
/// else in the customer experience.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = GoRouterRefresh(Supabase.instance.client.auth.onAuthStateChange);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = Supabase.instance.client.auth.currentSession;
      final loggingIn = state.matchedLocation == '/login';
      if (session == null) return loggingIn ? null : '/login';

      final role = session.user.appMetadata['role'] as String? ?? 'customer';
      final inCourier = state.matchedLocation.startsWith('/courier');
      if (loggingIn) return role == 'courier' ? '/courier' : '/';
      // keep couriers in courier mode by default, but allow them to browse as customer too
      if (role == 'courier' && state.matchedLocation == '/') return '/courier';
      if (role != 'courier' && inCourier) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/', builder: (_, __) => const CustomerShell()),
      GoRoute(path: '/courier', builder: (_, __) => const CourierShell()),
    ],
  );
});

/// Bridges a Supabase auth Stream to a Listenable for go_router.
class GoRouterRefresh extends ChangeNotifier {
  GoRouterRefresh(Stream<dynamic> stream) {
    notifyListeners();
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
