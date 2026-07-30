import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const cocoa = Color(0xFF4A342E);
  static const cream = Color(0xFFFFF5DE);
  static const coral = Color(0xFFFF7E67);
  static const mint = Color(0xFF62C6A5);
  static const sky = Color(0xFF72B7E8);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: coral,
        brightness: Brightness.light,
        surface: cream,
      ),
      scaffoldBackgroundColor: cream,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(color: cocoa, fontWeight: FontWeight.w900),
        headlineMedium: TextStyle(color: cocoa, fontWeight: FontWeight.w900),
        titleLarge: TextStyle(color: cocoa, fontWeight: FontWeight.w800),
        bodyLarge: TextStyle(color: cocoa),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: coral,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
