import 'package:flutter/material.dart';

/// Mirrors docs/branding/design-tokens.json — the single source of truth for the
/// Vendra brand, shared with web/admin (see web/src/theme/tokens.ts).
class VendraTokens {
  static const primary = Color(0xFF5A31F4);
  static const primaryDark = Color(0xFF4322C9);
  static const primaryDarker = Color(0xFF33199B);
  static const primaryLight = Color(0xFF7E5DF7);
  static const primaryLighter = Color(0xFFE9E3FE);

  static const emerald = Color(0xFF10B981);
  static const emeraldDark = Color(0xFF0E9F70);

  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);
  static const info = Color(0xFF3B82F6);

  static const n50 = Color(0xFFF8FAFC);
  static const n100 = Color(0xFFF1F5F9);
  static const n200 = Color(0xFFE2E8F0);
  static const n400 = Color(0xFF94A3B8);
  static const n500 = Color(0xFF64748B);
  static const n700 = Color(0xFF334155);
  static const n900 = Color(0xFF0F172A);

  /// Order/sub-order status → color, matching the web palette.
  static const Map<String, Color> status = {
    'placed': n500,
    'accepted': info,
    'preparing': Color(0xFF8B5CF6),
    'ready': warning,
    'courier_assigned': Color(0xFF6366F1),
    'picked_up': Color(0xFF0EA5E9),
    'on_the_way': Color(0xFF14B8A6),
    'delivered': emerald,
    'cancelled': error,
    'rejected': Color(0xFFDC2626),
  };

  static Color statusColor(String s) => status[s] ?? n500;
  static String statusLabel(String s) => s
      .split('_')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}
