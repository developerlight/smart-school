import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- KONSTANTA DESAIN ---
  static const _primarySeedColor = Colors.indigo;
  static const double _cardBorderRadius = 16.0;
  static const double _inputBorderRadius = 12.0;

  // --- TEMA TERANG (LIGHT THEME) ---
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _primarySeedColor,
      brightness: Brightness.light,
    );
    final textTheme = _createTextTheme(colorScheme);
    return _getThemeData(colorScheme, textTheme);
  }

  // --- TEMA GELAP (DARK THEME) ---
  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _primarySeedColor,
      brightness: Brightness.dark,
      background: Colors.grey[900],
    );
    final textTheme = _createTextTheme(colorScheme);
    return _getThemeData(colorScheme, textTheme);
  }

  // --- KONSTRUKTOR TEMA UTAMA ---
  static ThemeData _getThemeData(ColorScheme colorScheme, TextTheme textTheme) {
    final inputDecorationTheme = _createInputDecorationTheme(colorScheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      appBarTheme: _createAppBarTheme(colorScheme, textTheme),
      elevatedButtonTheme: _createElevatedButtonTheme(colorScheme, textTheme),
      listTileTheme: _createListTileTheme(textTheme),
      inputDecorationTheme: inputDecorationTheme,
      // -- PERBAIKAN: Gunakan tema yang sama untuk Dropdown --
      dropdownMenuTheme: DropdownMenuThemeData(inputDecorationTheme: inputDecorationTheme),
      bottomNavigationBarTheme: _createBottomNavBarTheme(colorScheme),
      scaffoldBackgroundColor: colorScheme.background,
    );
  }

  // --- HELPER UNTUK KOMPONEN ---

  static TextTheme _createTextTheme(ColorScheme colorScheme) {
    final baseTextTheme = GoogleFonts.poppinsTextTheme();
    final bodyColor = colorScheme.onSurface;
    final displayColor = colorScheme.onSurface;

    return baseTextTheme.copyWith(
      displaySmall: baseTextTheme.displaySmall!.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
      headlineMedium: baseTextTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold, letterSpacing: -0.5),
      headlineSmall: baseTextTheme.headlineSmall!.copyWith(fontWeight: FontWeight.bold, letterSpacing: -0.25),
      titleLarge: baseTextTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold),
      titleMedium: baseTextTheme.titleMedium!.copyWith(fontWeight: FontWeight.w600, fontSize: 17),
      bodyLarge: baseTextTheme.bodyLarge!.copyWith(fontSize: 16),
      bodyMedium: baseTextTheme.bodyMedium!.copyWith(color: bodyColor.withOpacity(0.75), fontSize: 14),
      labelLarge: baseTextTheme.labelLarge!.copyWith(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.5),
    ).apply(bodyColor: bodyColor, displayColor: displayColor);
  }

  static AppBarTheme _createAppBarTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return AppBarTheme(
      backgroundColor: colorScheme.surfaceVariant, // Warna lembut
      foregroundColor: colorScheme.onSurfaceVariant,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(color: colorScheme.onSurfaceVariant),
    );
  }

  static ElevatedButtonThemeData _createElevatedButtonTheme(ColorScheme colorScheme, TextTheme textTheme) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 1,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_inputBorderRadius)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: textTheme.labelLarge?.copyWith(color: colorScheme.onPrimary),
      ),
    );
  }

  static CardTheme _createCardTheme(ColorScheme colorScheme) {
    return CardTheme(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cardBorderRadius),
        side: BorderSide(color: colorScheme.outline.withOpacity(0.3), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
    );
  }

  static ListTileThemeData _createListTileTheme(TextTheme textTheme) {
    return ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_inputBorderRadius)),
      titleTextStyle: textTheme.titleMedium,
      subtitleTextStyle: textTheme.bodyMedium,
      horizontalTitleGap: 16.0,
    );
  }
  
  // -- PERBAIKAN: Tema Input yang Konsisten --
  static InputDecorationTheme _createInputDecorationTheme(ColorScheme colorScheme) {
    final isLight = colorScheme.brightness == Brightness.light;
    return InputDecorationTheme(
      filled: true,
      fillColor: isLight ? colorScheme.surfaceVariant.withOpacity(0.3) : colorScheme.surfaceVariant.withOpacity(0.2),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_inputBorderRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_inputBorderRadius),
        borderSide: BorderSide(color: colorScheme.outline.withOpacity(0.5), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_inputBorderRadius),
        borderSide: BorderSide(color: colorScheme.primary, width: 2.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_inputBorderRadius),
        borderSide: BorderSide(color: colorScheme.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_inputBorderRadius),
        borderSide: BorderSide(color: colorScheme.error, width: 2.5),
      ),
      labelStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.7)),
      floatingLabelStyle: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w600),
      prefixIconColor: colorScheme.onSurface.withOpacity(0.6),
    );
  }

  static BottomNavigationBarThemeData _createBottomNavBarTheme(ColorScheme colorScheme) {
    return BottomNavigationBarThemeData(
      backgroundColor: colorScheme.surfaceVariant,
      selectedItemColor: colorScheme.primary,
      unselectedItemColor: colorScheme.onSurfaceVariant.withOpacity(0.7),
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
      unselectedLabelStyle: const TextStyle(fontSize: 12),
    );
  }

  static DialogTheme _createDialogTheme(ColorScheme colorScheme) {
    return DialogTheme(
      backgroundColor: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cardBorderRadius),
      ),
      titleTextStyle: TextStyle(color: colorScheme.onSurface, fontSize: 20, fontWeight: FontWeight.bold),
    );
  }
}
