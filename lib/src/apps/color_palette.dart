import 'package:flutter/material.dart';

class ColorPalette {
  // Backgrounds - Premium Pearl/Sky
  static const Color background = Color(0xFFF0F2F5);
  static const Color surface = Colors.white;
  static const Color surfaceLight = Color(0xFFF8F9FA);

  // Brand Colors - Electric & Vibrant
  static const Color primary = Color(0xFF6366F1); // Electric Indigo
  static const Color secondary = Color(0xFF06B6D4); // Neon Cyan
  static const Color accent = Color(0xFFEC4899); // Pink Flare

  // Glows (Optimized)
  static Color primaryGlow = primary.withValues(alpha: 0.15);
  static Color secondaryGlow = secondary.withValues(alpha: 0.15);
  static Color accentGlow = accent.withValues(alpha: 0.15);

  // Typography - High Contrast
  static const Color textPrimary = Color(0xFF0F172A); // Slate 900
  static const Color textSecondary = Color(0xFF475569); // Slate 600
  static const Color textTertiary = Color(0xFF94A3B8); // Slate 400

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  static const LinearGradient accentGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFF818CF8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Optimized Ambient Glow Widget
  static Widget buildLuxGlow(
    Alignment alignment,
    Color color, {
    double size = 400,
  }) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    );
  }

  // Utility
  static Color white(double alpha) => Colors.white.withValues(alpha: alpha);
  static Color black(double alpha) => Colors.black.withValues(alpha: alpha);
}
