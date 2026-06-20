import 'package:flutter/material.dart';

/// Centralised colour palette for WaveGo.
///
/// The brand uses an electric blue primary with a teal secondary, tuned for
/// both light and dark Material 3 schemes.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFFFFB6A0); // peach
  static const Color primaryDark = Color(0xFFFB9E85);
  static const Color secondary = Color(0xFFFFFFFF); // white
  static const Color secondaryDark = Color(0xFFF8F3EE);

  // Semantic
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF2563EB);

  // Neutrals — light
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightOnSurface = Color(0xFF0F172A);
  static const Color lightOnSurfaceVariant = Color(0xFF64748B);
  static const Color lightBorder = Color(0xFFE2E8F0);

  // Neutrals — dark
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceVariant = Color(0xFF1F2937);
  static const Color darkOnSurface = Color(0xFFF1F5F9);
  static const Color darkOnSurfaceVariant = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF1E293B);

  // Common
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  /// Brand gradient used on hero surfaces and primary CTAs.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[primary, secondary],
  );
}
