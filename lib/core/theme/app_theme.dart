import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Light Theme Colors (Emerald B2B)
  static const Color primaryLight = Color(0xFF059669); // Emerald 600
  static const Color bgPageLight = Color(0xFFFAFAFA); // Zinc 50
  static const Color bgCardLight = Color(0xFFFFFFFF);
  static const Color textMainLight = Color(0xFF18181B); // Zinc 900
  static const Color textSubLight = Color(0xFF52525B); // Zinc 600
  static const Color borderLight = Color(0xFFE4E4E7); // Zinc 200

  // Dark Theme Colors (Emerald B2B Dark)
  static const Color primaryDark = Color(0xFF10B981); // Emerald 500
  static const Color bgPageDark = Color(0xFF000000); // Pure Black
  static const Color bgCardDark = Color(0xFF09090B); // Zinc 950
  static const Color textMainDark = Color(0xFFFAFAFA); // Zinc 50
  static const Color textSubDark = Color(0xFFA1A1AA); // Zinc 400
  static const Color borderDark = Color(0xFF27272A); // Zinc 800

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryLight,
      colorScheme: ColorScheme.light(
        primary: primaryLight,
        surface: bgCardLight,
        background: bgPageLight,
        onPrimary: Colors.white,
        onSurface: textMainLight,
        outline: borderLight,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme().copyWith(
        bodyLarge: const TextStyle(color: textMainLight, fontWeight: FontWeight.w500),
        bodyMedium: const TextStyle(color: textSubLight),
        titleLarge: const TextStyle(color: textMainLight, fontWeight: FontWeight.w900),
      ),
      scaffoldBackgroundColor: bgPageLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: bgPageLight,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: textMainLight),
        titleTextStyle: TextStyle(
          color: textMainLight,
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: bgCardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: borderLight),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgCardLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryLight, width: 2),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryDark,
      colorScheme: ColorScheme.dark(
        primary: primaryDark,
        surface: bgCardDark,
        background: bgPageDark,
        onPrimary: Colors.black,
        onSurface: textMainDark,
        outline: borderDark,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(ThemeData.dark().textTheme).copyWith(
        bodyLarge: const TextStyle(color: textMainDark, fontWeight: FontWeight.w500),
        bodyMedium: const TextStyle(color: textSubDark),
        titleLarge: const TextStyle(color: textMainDark, fontWeight: FontWeight.w900),
      ),
      scaffoldBackgroundColor: bgPageDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: bgPageDark,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: textMainDark),
        titleTextStyle: TextStyle(
          color: textMainDark,
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: bgCardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: borderDark),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgCardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryDark, width: 2),
        ),
      ),
    );
  }
}
