
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- KONSTANTA DESAIN ---
  static const _primarySeedColor = Colors.blue;
  static const double _cardBorderRadius = 16.0;

  // --- TEMA TERANG (LIGHT THEME) ---
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _primarySeedColor,
      brightness: Brightness.light,
    );

    final textTheme = _createTextTheme(colorScheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      appBarTheme: _createAppBarTheme(colorScheme, textTheme),
      elevatedButtonTheme: _createElevatedButtonTheme(colorScheme, textTheme),
      cardTheme: _createCardTheme(colorScheme),
      listTileTheme: _createListTileTheme(textTheme),
      inputDecorationTheme: _createInputDecorationTheme(colorScheme),
      bottomNavigationBarTheme: _createBottomNavBarTheme(colorScheme),
      scaffoldBackgroundColor: colorScheme.background, // Latar belakang utama
    );
  }

  // --- TEMA GELAP (DARK THEME) ---
  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _primarySeedColor,
      brightness: Brightness.dark,
    );

    final textTheme = _createTextTheme(colorScheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      appBarTheme: _createAppBarTheme(colorScheme, textTheme),
      elevatedButtonTheme: _createElevatedButtonTheme(colorScheme, textTheme),
      cardTheme: _createCardTheme(colorScheme),
      listTileTheme: _createListTileTheme(textTheme),
      inputDecorationTheme: _createInputDecorationTheme(colorScheme),
      bottomNavigationBarTheme: _createBottomNavBarTheme(colorScheme),
      scaffoldBackgroundColor: colorScheme.background,
    );
  }


  // --- HELPER UNTUK KOMPONEN ---

  static TextTheme _createTextTheme(ColorScheme colorScheme) {
    final baseTextTheme = GoogleFonts.poppinsTextTheme();
    return baseTextTheme.copyWith(
      displaySmall: baseTextTheme.displaySmall!.copyWith(
        fontWeight: FontWeight.bold,
        color: colorScheme.primary,
      ),
      headlineMedium: baseTextTheme.headlineMedium!.copyWith(
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      titleLarge: baseTextTheme.titleLarge!.copyWith(
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      titleMedium: baseTextTheme.titleMedium!.copyWith(
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      bodyLarge: baseTextTheme.bodyLarge!.copyWith(
        color: colorScheme.onSurface,
        fontSize: 16,
      ),
      bodyMedium: baseTextTheme.bodyMedium!.copyWith(
        color: colorScheme.onSurface.withOpacity(0.75),
        fontSize: 14,
      ),
      labelLarge: baseTextTheme.labelLarge!.copyWith(
        fontWeight: FontWeight.bold,
        fontSize: 16,
      ),
    ).apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );
  }

  static AppBarTheme _createAppBarTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      centerTitle: false, // Judul rata kiri untuk tampilan modern
      titleTextStyle: textTheme.titleLarge,
    );
  }

  static ElevatedButtonThemeData _createElevatedButtonTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 5, // Efek 'lifted'
        shadowColor: colorScheme.primary.withOpacity(0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_cardBorderRadius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
        textStyle: textTheme.labelLarge,
      ),
    );
  }

  static CardTheme _createCardTheme(ColorScheme colorScheme) {
    return CardTheme(
      elevation: 4.0, // Bayangan lebih dalam
      shadowColor: colorScheme.shadow.withOpacity(0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cardBorderRadius),
        side: BorderSide(
          color: colorScheme.outline.withOpacity(0.2),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
    );
  }

  static ListTileThemeData _createListTileTheme(TextTheme textTheme) {
    return ListTileThemeData(
      titleTextStyle: textTheme.titleMedium,
      subtitleTextStyle: textTheme.bodyMedium,
      horizontalTitleGap: 20.0,
      dense: false,
    );
  }

  static InputDecorationTheme _createInputDecorationTheme(ColorScheme colorScheme) {
    return InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceVariant.withOpacity(0.5), // Lebih subtle
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_cardBorderRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_cardBorderRadius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_cardBorderRadius),
        borderSide: BorderSide(
          color: colorScheme.primary,
          width: 2.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_cardBorderRadius),
        borderSide: BorderSide(
          color: colorScheme.error,
          width: 2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_cardBorderRadius),
        borderSide: BorderSide(
          color: colorScheme.error,
          width: 2.5,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      floatingLabelStyle: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w600),
    );
  }

  static BottomNavigationBarThemeData _createBottomNavBarTheme(ColorScheme colorScheme) {
    return BottomNavigationBarThemeData(
      backgroundColor: colorScheme.surface,
      selectedItemColor: colorScheme.primary,
      unselectedItemColor: colorScheme.onSurface.withOpacity(0.6),
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
    );
  }
}
