# Vendra — Mobile (Flutter: Customer + Courier)

Cross-platform Flutter app: the customer experience **and** courier mode. Authenticates with
Supabase and calls the real Vendra Spring Boot API — no mock data.

- **Stack:** Flutter · Material 3 (brand seed `#5A31F4`) · Riverpod · go_router · Dio ·
  `supabase_flutter` (auth + Realtime) · `flutter_map` (live tracking) · google_fonts.

> **Status:** scaffolded and functional (`flutter analyze` clean). The customer browse/orders/live
> tracking and the full courier flow (availability → offers → accept → deliver → location pings,
> with a map) are wired to the real API. Catalog detail/cart/checkout-with-Stripe screens are the
> next build pass — the API client (`lib/data/api_client.dart`) already exposes every endpoint.

## Setup

```bash
cp env.example.json env.json          # fill Supabase URL + anon key + API base URL
flutter pub get
flutter run --dart-define-from-file=env.json
```

`API_BASE_URL` defaults to `http://10.0.2.2:8080` (Android emulator → host machine). Use your LAN IP
for a physical device.

### Branding (app icon + splash)

See `assets/branding/README.md` — export the icons from `../docs/branding/`, then:
```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Structure

```
lib/
  config/env.dart            compile-time config (--dart-define-from-file)
  theme/                     tokens.dart (mirrors design-tokens.json) + app_theme.dart (M3 seed)
  data/api_client.dart       Dio client + Supabase JWT interceptor (mirrors docs/openapi.json)
  state/providers.dart       Riverpod: api, auth changes, session, role
  router.dart                go_router with role-aware redirect (courier vs customer)
  screens/
    login_screen.dart
    customer/                customer_shell (browse/orders/account) + order_tracking (live map)
    courier/                 courier_shell (availability, offers, active delivery + map)
  widgets/                   logo, money helpers
```

Role is read from the Supabase JWT `app_metadata.role`; couriers land in courier mode, everyone else
in the customer experience.
