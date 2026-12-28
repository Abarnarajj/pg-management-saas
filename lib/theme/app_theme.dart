import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFF000000);
  static const Color cardSurface = Color(0xFF1C1C1E);
  static const Color cardSurfaceAlt = Color(0xFF262629);
  static const Color pinkAccent = Color(0xFFF8BBD0);
  static const Color whiteText = Color(0xFFFFFFFF);
  static const Color mutedText = Color(0xFFB3B3BA);
  static const Color outline = Color(0xFF323236);

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: pinkAccent,
      onPrimary: Colors.black,
      primaryContainer: Color(0xFF4A2535),
      onPrimaryContainer: pinkAccent,
      secondary: pinkAccent,
      onSecondary: Colors.black,
      secondaryContainer: Color(0xFF2C2C30),
      onSecondaryContainer: whiteText,
      surface: cardSurface,
      onSurface: whiteText,
      onSurfaceVariant: mutedText,
      outline: outline,
      outlineVariant: outline,
      error: Color(0xFFFF6B6B),
      onError: Colors.black,
      errorContainer: Color(0xFF4A1C1C),
      onErrorContainer: Color(0xFFFFD6D6),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: whiteText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: outline),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF111113),
        surfaceTintColor: Colors.transparent,
        indicatorColor: pinkAccent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? pinkAccent : mutedText,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? Colors.black : mutedText,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardSurfaceAlt,
        labelStyle: const TextStyle(color: mutedText),
        hintStyle: const TextStyle(color: mutedText),
        prefixIconColor: pinkAccent,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: pinkAccent, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: pinkAccent,
          foregroundColor: Colors.black,
          disabledBackgroundColor: const Color(0xFF3A3A3E),
          disabledForegroundColor: mutedText,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: pinkAccent,
          side: const BorderSide(color: pinkAccent),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: pinkAccent,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: pinkAccent,
        foregroundColor: Colors.black,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardSurfaceAlt,
        selectedColor: pinkAccent,
        labelStyle: const TextStyle(color: whiteText),
        side: const BorderSide(color: outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      dividerTheme: const DividerThemeData(color: outline),
    );
  }
}
