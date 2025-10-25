
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Konstanta untuk warna dasar dan padding
  static const _primarySeedColor = Colors.deepPurple;
  static const double _cardElevation = 2.0;
  static const double _cardBorderRadius = 12.0;

  // Tema utama untuk mode terang (light mode)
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
    );
  }

  // Tema utama untuk mode gelap (dark mode)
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
    );
  }

  // Pribadi (private) helper methods untuk membuat komponen tema

  static TextTheme _createTextTheme(ColorScheme colorScheme) {
    return GoogleFonts.poppinsTextTheme().copyWith(
      headlineSmall: GoogleFonts.poppins(
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      titleLarge: GoogleFonts.poppins(
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      titleMedium: GoogleFonts.poppins(
        fontWeight: FontWeight.w600, // Sedikit lebih tebal
        color: colorScheme.onSurface,
      ),
      bodyLarge: GoogleFonts.poppins(
        color: colorScheme.onSurface,
      ),
      bodyMedium: GoogleFonts.poppins(
        color: colorScheme.onSurface.withOpacity(0.8),
      ),
    );
  }

  static AppBarTheme _createAppBarTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: colorScheme.onSurface,
      ),
    );
  }

  static ElevatedButtonThemeData _createElevatedButtonTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_cardBorderRadius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  static CardTheme _createCardTheme(ColorScheme colorScheme) {
    return CardTheme(
      elevation: _cardElevation,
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
      horizontalTitleGap: 16.0,
    );
  }

  static InputDecorationTheme _createInputDecorationTheme(ColorScheme colorScheme) {
    return InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.onSurface.withOpacity(0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_cardBorderRadius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_cardBorderRadius),
        borderSide: BorderSide(
          color: colorScheme.primary,
          width: 2,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }

  static BottomNavigationBarThemeData _createBottomNavBarTheme(ColorScheme colorScheme) {
    return BottomNavigationBarThemeData(
      backgroundColor: colorScheme.surface,
      selectedItemColor: colorScheme.primary,
      unselectedItemColor: colorScheme.onSurface.withOpacity(0.6),
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    );
  }
}
