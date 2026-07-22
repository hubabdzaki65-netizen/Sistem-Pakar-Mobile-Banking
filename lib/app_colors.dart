import 'package:flutter/material.dart';

// Shared color palette for the whole app.
// Defined once here so main.dart and auth_screen.dart never collide
// on a duplicate top-level name.
class AppColors {
  AppColors._();

  // Core brand colors — deep emerald teal instead of the generic blue/purple
  static const Color primary = Color(0xFF0F6E56); // emerald teal
  static const Color primaryDark = Color(0xFF073B30); // deep pine, gradient end

  // Signature accent — used sparingly for emphasis (VISA text, CTA links,
  // the balance rule on the bank card). Not used for structural elements.
  static const Color accent = Color(0xFFF6F5F1); // warm gold

  // Neutrals
  static const Color background = Color(0xFFF6F5F1); // warm off-white page bg
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF14231F); // teal-tinted charcoal
  static const Color textSecondary = Color(0xFF6B7570); // muted sage grey
  static const Color skeleton = Color(0xFFE7E3D8); // warm-tinted placeholder
}
