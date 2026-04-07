import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Design system typography
/// Using Poppins for headings, Inter for body text
class AppTypography {
  AppTypography._();

  // Emoji font fallbacks for cross-platform emoji rendering
  static const List<String> _emojiFontFallback = [
    'Apple Color Emoji', // iOS/macOS
    'Segoe UI Emoji', // Windows
    'Noto Color Emoji', // Android
    'Roboto', // Android fallback
    'Arial', // Cross-platform fallback
  ];

  // ============================================
  // BASE TEXT STYLES
  // ============================================

  static String? get _headingFont => GoogleFonts.poppins().fontFamily;
  static String? get _bodyFont => GoogleFonts.inter().fontFamily;
  static String? get _readerFont => GoogleFonts.merriweather().fontFamily;

  // ============================================
  // DISPLAY STYLES (Hero text, splash screens)
  // ============================================

  static TextStyle displayLarge = TextStyle(
    fontFamily: _headingFont,
    fontSize: 57,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
    height: 1.12,
  );

  static TextStyle displayMedium = TextStyle(
    fontFamily: _headingFont,
    fontSize: 45,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.16,
  );

  static TextStyle displaySmall = TextStyle(
    fontFamily: _headingFont,
    fontSize: 36,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.22,
  );

  // ============================================
  // HEADLINE STYLES (Section headers, titles)
  // ============================================

  static TextStyle headlineLarge = TextStyle(
    fontFamily: _headingFont,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.25,
  );

  static TextStyle headlineMedium = TextStyle(
    fontFamily: _headingFont,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.29,
  );

  static TextStyle headlineSmall = TextStyle(
    fontFamily: _headingFont,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.33,
  );

  // ============================================
  // TITLE STYLES (Card titles, list headers)
  // ============================================

  static TextStyle titleLarge = TextStyle(
    fontFamily: _headingFont,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.27,
    fontFamilyFallback: _emojiFontFallback,
  );

  static TextStyle titleMedium = TextStyle(
    fontFamily: _headingFont,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
    height: 1.33,
    fontFamilyFallback: _emojiFontFallback,
  );

  static TextStyle titleSmall = TextStyle(
    fontFamily: _headingFont,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.43,
    fontFamilyFallback: _emojiFontFallback,
  );

  // ============================================
  // BODY STYLES (Main content)
  // ============================================

  static TextStyle bodyLarge = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.5,
    height: 1.5,
    fontFamilyFallback: _emojiFontFallback,
  );

  static TextStyle bodyMedium = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.43,
    fontFamilyFallback: _emojiFontFallback,
  );

  static TextStyle bodySmall = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.33,
    fontFamilyFallback: _emojiFontFallback,
  );

  // ============================================
  // LABEL STYLES (Buttons, chips, badges)
  // ============================================

  static TextStyle labelLarge = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.43,
    fontFamilyFallback: _emojiFontFallback,
  );

  static TextStyle labelMedium = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.33,
    fontFamilyFallback: _emojiFontFallback,
  );

  static TextStyle labelSmall = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.45,
    fontFamilyFallback: _emojiFontFallback,
  );

  // ============================================
  // READER STYLES (For PDF reader mode)
  // ============================================

  static TextStyle readerBody = TextStyle(
    fontFamily: _readerFont,
    fontSize: 18,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.8,
  );

  static TextStyle readerHeading = TextStyle(
    fontFamily: _readerFont,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.4,
  );

  // ============================================
  // SPECIAL STYLES
  // ============================================

  static TextStyle buttonLarge = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.25,
  );

  static TextStyle buttonMedium = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.43,
  );

  static TextStyle buttonSmall = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.33,
  );

  static TextStyle caption = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 10,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.4,
  );

  static TextStyle overline = TextStyle(
    fontFamily: _bodyFont,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.5,
    height: 1.6,
  );

  // ============================================
  // HELPER METHODS
  // ============================================

  /// Creates a TextTheme for Material theme
  static TextTheme get textTheme => TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );

  /// Apply color to text style
  static TextStyle withColor(TextStyle style, Color color) {
    return style.copyWith(color: color);
  }

  /// Apply weight to text style
  static TextStyle withWeight(TextStyle style, FontWeight weight) {
    return style.copyWith(fontWeight: weight);
  }

  /// Light theme text colors
  static TextTheme get lightTextTheme => textTheme.apply(
    bodyColor: AppColors.onSurfaceLight,
    displayColor: AppColors.onSurfaceLight,
  );

  /// Dark theme text colors
  static TextTheme get darkTextTheme => textTheme.apply(
    bodyColor: AppColors.onSurfaceDark,
    displayColor: AppColors.onSurfaceDark,
  );
}
