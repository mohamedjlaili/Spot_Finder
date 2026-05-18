import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_application_1/core/constants/app_color.dart';

class AppTheme {
  // ── Light theme (not used but kept for completeness) ──────────────
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: AppColor.buttonPrimaryColor,
      scaffoldBackgroundColor: Colors.white,
    );
  }

  // ── Dark Premium Theme ────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColor.buttonPrimaryColor,
      scaffoldBackgroundColor: AppColor.primaryColor,
      colorScheme: const ColorScheme.dark(
        primary: AppColor.buttonPrimaryColor,
        secondary: AppColor.buttonSecondaryColor,
        tertiary: AppColor.accentFuchsia,
        surface: AppColor.surfaceColor,
        error: AppColor.errorColor,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700),
        displayMedium: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
        headlineLarge: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700),
        headlineMedium: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
        titleLarge: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.inter(color: Colors.white),
        bodyMedium: GoogleFonts.inter(color: AppColor.textSecondaryColor),
        labelLarge: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColor.inputFillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColor.whiteBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColor.buttonPrimaryColor, width: 1.5),
        ),
        hintStyle: GoogleFonts.inter(color: AppColor.iconColor, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.buttonPrimaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  // ── Background Gradient ───────────────────────────────────────────
  static BoxDecoration getBackgroundDecoration() {
    return const BoxDecoration(gradient: AppColor.bgGradient);
  }

  // ── Input Decoration ──────────────────────────────────────────────
  static InputDecoration getInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
    TextStyle? errorStyle,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.inter(color: AppColor.iconColor, fontSize: 14),
      prefixIcon: Icon(prefixIcon, color: AppColor.iconColor, size: 20),
      suffixIcon: suffixIcon,
      fillColor: AppColor.inputFillColor,
      filled: true,
      errorStyle: errorStyle ?? GoogleFonts.inter(color: AppColor.errorColor, fontSize: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColor.whiteBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColor.buttonPrimaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColor.errorColor, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColor.errorColor, width: 1.5),
      ),
    );
  }

  // ── Button Styles ─────────────────────────────────────────────────
  static ButtonStyle getPrimaryButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColor.buttonPrimaryColor,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 0,
    );
  }

  static ButtonStyle getSecondaryButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColor.surfaceColor2,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColor.glassBorder),
      ),
      elevation: 0,
    );
  }

  // ── Text Styles ───────────────────────────────────────────────────
  static TextStyle getHeadlineStyle({double fontSize = 24, Color color = Colors.white}) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: color,
      letterSpacing: -0.5,
    );
  }

  static TextStyle getBodyStyle({double fontSize = 14, Color color = AppColor.textSecondaryColor}) {
    return GoogleFonts.inter(fontSize: fontSize, color: color);
  }
}