import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tokens.dart';

/// Material 3 theme seeded from the Vendra brand indigo, with Plus Jakarta Sans
/// (display) + Inter (body) to match web/admin.
class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: VendraTokens.primary,
      primary: VendraTokens.primary,
      secondary: VendraTokens.emerald,
      brightness: Brightness.light,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: VendraTokens.n50,
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        displaySmall: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        headlineMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        headlineSmall: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        titleLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: VendraTokens.n900,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: VendraTokens.n200),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VendraTokens.n200),
        ),
      ),
      chipTheme: const ChipThemeData(side: BorderSide.none),
    );
  }
}
