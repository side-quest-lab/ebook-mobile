import 'package:flutter/material.dart';

/// Design system colors for E Library
/// Based on Material 3 color system with custom brand colors
class AppColors {
  AppColors._();

  // ============================================
  // BRAND COLORS
  // ============================================

  /// Primary brand color - Dark Green (Trust, Knowledge)
  static const Color primary = Color(0xFF00522C);
  static const Color primaryLight = Color(0xFF1A6B45);
  static const Color primaryDark = Color(0xFF003D20);

  /// Secondary brand color - Green (Growth, Energy)
  static const Color secondary = Color(0xFF009B53);
  static const Color secondaryLight = Color(0xFF33AF75);
  static const Color secondaryDark = Color(0xFF007A42);

  /// Accent color - Warm Amber (Warmth, Highlights)
  static const Color accent = Color(0xFFF5A623);
  static const Color accentLight = Color(0xFFF7B84D);
  static const Color accentDark = Color(0xFFD4901F);

  // ============================================
  // SEMANTIC COLORS
  // ============================================

  static const Color success = Color(0xFF27AE60);
  static const Color successLight = Color(0xFFD4EFDF);
  static const Color successDark = Color(0xFF1E8449);

  static const Color warning = Color(0xFFF39C12);
  static const Color warningLight = Color(0xFFFCF3CF);
  static const Color warningDark = Color(0xFFD68910);

  static const Color error = Color(0xFFE74C3C);
  static const Color errorLight = Color(0xFFFADBD8);
  static const Color errorDark = Color(0xFFC0392B);

  static const Color info = Color(0xFF3498DB);
  static const Color infoLight = Color(0xFFD4E6F1);
  static const Color infoDark = Color(0xFF2874A6);

  // ============================================
  // NEUTRAL COLORS
  // ============================================

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // Light theme neutrals
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey400 = Color(0xFFBDBDBD);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey800 = Color(0xFF424242);
  static const Color grey900 = Color(0xFF212121);

  // ============================================
  // SURFACE COLORS - LIGHT THEME
  // ============================================

  static const Color backgroundLight = Color(0xFFF7F8FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFF0F2F5);
  static const Color onSurfaceLight = Color(0xFF1A1C1E);
  static const Color onSurfaceVariantLight = Color(0xFF44474E);
  static const Color outlineLight = Color(0xFF74777F);
  static const Color outlineVariantLight = Color(0xFFC4C6D0);

  // ============================================
  // SURFACE COLORS - DARK THEME
  // ============================================

  static const Color backgroundDark = Color(0xFF1A1A2E);
  static const Color surfaceDark = Color(0xFF252538);
  static const Color surfaceVariantDark = Color(0xFF2D2D44);
  static const Color onSurfaceDark = Color(0xFFE3E2E6);
  static const Color onSurfaceVariantDark = Color(0xFFC4C6D0);
  static const Color outlineDark = Color(0xFF8E9099);
  static const Color outlineVariantDark = Color(0xFF44474E);

  // ============================================
  // GRADIENTS
  // ============================================

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, accentLight],
  );

  static const LinearGradient darkOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xCC000000)],
  );

  static const LinearGradient lightOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00FFFFFF), Color(0xCCFFFFFF)],
  );

  // Premium/Gold gradient for special elements
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD700), Color(0xFFFFA500), Color(0xFFFF8C00)],
  );

  // ============================================
  // BOOK FORMAT COLORS
  // ============================================

  static const Color physicalBook = Color(0xFF8B4513); // Saddle brown
  static const Color pdfBook = Color(0xFF2196F3); // Blue
  static const Color audioBook = Color(0xFF9C27B0); // Purple

  // ============================================
  // STATUS COLORS
  // ============================================

  static const Color available = success;
  static const Color borrowed = info;
  static const Color overdue = error;
  static const Color reserved = warning;
}
