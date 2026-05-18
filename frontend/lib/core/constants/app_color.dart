import 'package:flutter/material.dart';

class AppColor {
  // ── Deep Midnight Background ──────────────────────────────────────
  static const Color primaryColor    = Color(0xFF060614);
  static const Color secondaryColor  = Color(0xFF0D0D20);

  static const Color backgroundColor = Colors.transparent;
  static const Color textColor       = Color(0xFFFFFFFF);
  static const Color textSecondaryColor = Color(0xFF9CA3AF);

  // ── Background Gradients ──────────────────────────────────────────
  static const Color gradientTop    = Color(0xFF060614);
  static const Color gradientMiddle = Color(0xFF0D0D20);
  static const Color gradientBottom = Color(0xFF07070F);

  // ── Primary Accent — Indigo ───────────────────────────────────────
  static const Color buttonPrimaryColor   = Color(0xFF6366F1); // Indigo 500
  static const Color buttonSecondaryColor = Color(0xFF8B5CF6); // Violet 500

  // ── Pop Accents ───────────────────────────────────────────────────
  static const Color accentFuchsia = Color(0xFFEC4899); // Pink/Fuchsia
  static const Color accentTeal    = Color(0xFF06B6D4); // Cyan 500
  static const Color accentEmerald = Color(0xFF10B981); // Emerald 500
  static const Color accentAmber   = Color(0xFFF59E0B); // Amber 500

  // ── UI Components ─────────────────────────────────────────────────
  static const Color inputFillColor  = Color(0x301A1A3E); // Translucent indigo-tint
  static const Color cardColor       = Color(0x401A1A3E);
  static const Color surfaceColor    = Color(0xFF12122A);
  static const Color surfaceColor2   = Color(0xFF1A1A35);

  // ── Status ────────────────────────────────────────────────────────
  static const Color successColor = Color(0xFF10B981);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color errorColor   = Color(0xFFEF4444);

  static const Color iconColor = Color(0xFF9CA3AF);

  // ── Borders & Glassmorphism ───────────────────────────────────────
  static const Color glassBorder  = Color(0x336366F1); // Indigo tinted border
  static const Color neonBorder   = Color(0x806366F1);
  static const Color whiteBorder  = Color(0x1AFFFFFF);

  // ── Gradient Helpers ──────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [buttonPrimaryColor, buttonSecondaryColor],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient vibrantGradient = LinearGradient(
    colors: [buttonPrimaryColor, accentFuchsia],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient tealGradient = LinearGradient(
    colors: [accentTeal, buttonPrimaryColor],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [gradientTop, gradientMiddle, gradientBottom],
    stops: [0.0, 0.5, 1.0],
  );
}