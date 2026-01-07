import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Katkout Palette: Yellow, Orange, Brown
  static const Color primaryColor = Color(0xFFFDD835); // Bright Yellow
  static const Color secondaryColor = Color(0xFFF57F17); // Orange
  static const Color backgroundColor = Color(0xFFFFFDE7); // Very Light Cream
  static const Color tornPaperColor = Colors.white;
  static const Color warmPaperColor = Color(0xFFF9F5EB); // Creamy/Beige Paper
  static const Color charcoalColor = Color(0xFF4E342E); // Warm Brown

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: backgroundColor,
      primaryColor: primaryColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        secondary: secondaryColor,
        surface: backgroundColor,
      ),
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontFamily: GoogleFonts.caveat().fontFamily,
          fontFamilyFallback: [GoogleFonts.arefRuqaa().fontFamily!],
          fontSize: 48,
          fontWeight: FontWeight.bold,
          color: charcoalColor,
        ),
        headlineLarge: TextStyle(
          fontFamily: GoogleFonts.caveat().fontFamily,
          fontFamilyFallback: [GoogleFonts.arefRuqaa().fontFamily!],
          fontSize: 100,
          fontWeight: FontWeight.bold,
          color: primaryColor,
        ),
        headlineMedium: TextStyle(
          fontFamily: GoogleFonts.caveat().fontFamily,
          fontFamilyFallback: [GoogleFonts.arefRuqaa().fontFamily!],
          fontSize: 50,
          fontWeight: FontWeight.bold,
          color: charcoalColor,
        ),
        titleLarge: TextStyle(
          fontFamily: GoogleFonts.caveat().fontFamily,
          fontFamilyFallback: [GoogleFonts.arefRuqaa().fontFamily!],
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: charcoalColor,
        ),
        bodyLarge: TextStyle(
          fontFamily: GoogleFonts.caveat().fontFamily,
          fontFamilyFallback: [GoogleFonts.arefRuqaa().fontFamily!],
          fontSize: 26,
          color: charcoalColor,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: TextStyle(
          fontFamily: GoogleFonts.caveat().fontFamily,
          fontFamilyFallback: [GoogleFonts.arefRuqaa().fontFamily!],
          fontSize: 22,
          color: charcoalColor.withValues(alpha: 0.8),
          fontWeight: FontWeight.w600,
        ),
        labelLarge: TextStyle(
          fontFamily: GoogleFonts.caveat().fontFamily,
          fontFamilyFallback: [GoogleFonts.arefRuqaa().fontFamily!],
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: charcoalColor,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: charcoalColor),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        },
      ),
    );
  }
}
