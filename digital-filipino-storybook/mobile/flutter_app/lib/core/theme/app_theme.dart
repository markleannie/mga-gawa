import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AppTheme {
  static const headingFont = 'Baloo2';
  static const readingFont = 'Andika';
  static bool _licensesRegistered = false;

  static void registerFontLicenses() {
    if (_licensesRegistered) return;
    _licensesRegistered = true;
    for (final entry
        in {headingFont: 'baloo2', readingFont: 'andika'}.entries) {
      LicenseRegistry.addLicense(() async* {
        final license =
            await rootBundle.loadString('assets/fonts/${entry.value}/OFL.txt');
        yield LicenseEntryWithLineBreaks([entry.key], license);
      });
    }
  }

  static TextTheme _textTheme(Brightness brightness) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: readingFont,
    ).textTheme;
    TextStyle? heading(TextStyle? style, FontWeight weight) => style?.copyWith(
          fontFamily: headingFont,
          fontWeight: weight,
          height: 1.25,
          letterSpacing: 0,
        );
    return base.copyWith(
      displayLarge: heading(base.displayLarge, FontWeight.w800),
      displayMedium: heading(base.displayMedium, FontWeight.w800),
      displaySmall: heading(base.displaySmall, FontWeight.w800),
      headlineLarge: heading(base.headlineLarge, FontWeight.w800),
      headlineMedium: heading(base.headlineMedium, FontWeight.w800),
      headlineSmall: heading(base.headlineSmall, FontWeight.w800),
      titleLarge: heading(base.titleLarge, FontWeight.w700),
      titleMedium:
          heading(base.titleMedium, FontWeight.w700)?.copyWith(fontSize: 18),
      titleSmall:
          heading(base.titleSmall, FontWeight.w600)?.copyWith(fontSize: 16),
      labelLarge:
          heading(base.labelLarge, FontWeight.w600)?.copyWith(fontSize: 16),
      labelMedium:
          heading(base.labelMedium, FontWeight.w600)?.copyWith(fontSize: 14),
      labelSmall: heading(base.labelSmall, FontWeight.w500),
      bodyLarge: base.bodyLarge?.copyWith(fontSize: 18, height: 1.5),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: 16, height: 1.5),
      bodySmall: base.bodySmall?.copyWith(fontSize: 14, height: 1.4),
    );
  }

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: readingFont,
    textTheme: _textTheme(Brightness.light),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF2E7D32),
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFF8F9F6),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
    ),
    cardTheme: const CardTheme(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: Color(0xFFE6E6E6)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFF2E7D32).withOpacity(0.12),
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(
            fontFamily: headingFont,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.25),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE6E6E6)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: readingFont,
    textTheme: _textTheme(Brightness.dark),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF66BB6A),
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
    cardTheme: CardTheme(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF3A3A3A)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      elevation: 0,
      labelTextStyle: WidgetStatePropertyAll(TextStyle(
          fontFamily: headingFont,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.25)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );
}
