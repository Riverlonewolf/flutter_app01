import 'package:flutter/material.dart';

class AppTheme {
  // Deep Navy Blue
  static const Color primaryColor = Color(0xFF1A237E); 
  // Clean White
  static const Color backgroundColor = Color(0xFFFFFFFF); 
  static const Color surfaceColor = Color(0xFFF8F9FA); // Slightly off-white for cards
  static const Color textPrimaryColor = Color(0xFF212529);
  static const Color textSecondaryColor = Color(0xFF6C757D);
  static const Color accentColor = Color(0xFF0D47A1); // Slightly lighter blue for accents

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: backgroundColor,
      primaryColor: primaryColor,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: accentColor,
        surface: surfaceColor,
        onPrimary: Colors.white,
        onSurface: textPrimaryColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: backgroundColor,
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 2,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
        titleMedium: TextStyle(color: textPrimaryColor, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: textPrimaryColor),
        bodyMedium: TextStyle(color: textSecondaryColor),
      ),
    );
  }
}
