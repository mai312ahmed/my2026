import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF7C4DFF);
  static const Color secondaryColor = Color(0xFF4DB6AC);
  static const Color backgroundColor = Colors.white;
  static const Color tornPaperColor = Colors.white;
  static const Color warmPaperColor = Color(0xFFF9F5EB);
  static const Color charcoalColor = Color(0xFF2C2C2C);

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
      textTheme: GoogleFonts.caveatTextTheme().copyWith(
        displayLarge: GoogleFonts.caveat(
          fontSize: 42,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
        headlineLarge: GoogleFonts.caveat(
          fontSize: 110,
          fontWeight: FontWeight.bold,
          color: primaryColor,
        ),
        headlineMedium: GoogleFonts.caveat(
          fontSize: 48,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
        titleLarge: GoogleFonts.caveat(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
        bodyLarge: GoogleFonts.caveat(
          fontSize: 22,
          color: Colors.black87,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: GoogleFonts.caveat(
          fontSize: 18,
          color: Colors.black54,
          fontWeight: FontWeight.w500,
        ),
        labelLarge: GoogleFonts.caveat(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.black),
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
