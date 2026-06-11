import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static const String _headingFont = 'Geist';
  static const String _bodyFont = 'Geist';
  static const String _codeFont = 'GeistMono';

  static const List<String> _emojiFontFallback = [
    'Apple Color Emoji',
    'Segoe UI Emoji',
    'Noto Color Emoji',
    'Roboto',
    'Arial',
  ];

  static const List<String> _fontFamilyFallback = _emojiFontFallback;

  static TextStyle displayLarge = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 64,
    fontWeight: FontWeight.w400,
    letterSpacing: -1.5,
    height: 1.05,
  );

  static TextStyle displayMedium = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 48,
    fontWeight: FontWeight.w400,
    letterSpacing: -1,
    height: 1.1,
  );

  static TextStyle displaySmall = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 36,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.5,
    height: 1.15,
  );

  static TextStyle headlineLarge = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 28,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.3,
    height: 1.2,
  );

  static TextStyle headlineMedium = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 28,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.3,
    height: 1.2,
  );

  static TextStyle headlineSmall = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 28,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.3,
    height: 1.2,
  );

  static TextStyle titleLarge = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 22,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.3,
    fontFamilyFallback: _fontFamilyFallback,
  );

  static TextStyle titleMedium = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.4,
    fontFamilyFallback: _fontFamilyFallback,
  );

  static TextStyle titleSmall = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.4,
    fontFamilyFallback: _fontFamilyFallback,
  );

  static TextStyle bodyLarge = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.55,
    fontFamilyFallback: _fontFamilyFallback,
  );

  static TextStyle bodyMedium = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.55,
    fontFamilyFallback: _fontFamilyFallback,
  );

  static TextStyle bodySmall = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.4,
    fontFamilyFallback: _fontFamilyFallback,
  );

  static TextStyle labelLarge = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1,
    fontFamilyFallback: _fontFamilyFallback,
  );

  static TextStyle labelMedium = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.4,
    fontFamilyFallback: _fontFamilyFallback,
  );

  static TextStyle labelSmall = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.5,
    height: 1.4,
    fontFamilyFallback: _fontFamilyFallback,
  );

  static TextStyle readerBody = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 18,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.8,
  );

  static TextStyle readerHeading = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 24,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.4,
  );

  static TextStyle buttonLarge = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.25,
  );

  static TextStyle buttonMedium = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1,
  );

  static TextStyle buttonSmall = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.33,
  );

  static TextStyle caption = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.4,
  );

  static TextStyle overline = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.5,
    height: 1.4,
  );

  static TextStyle code = const TextStyle(
    fontFamily: _codeFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.6,
  );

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

  static TextStyle withColor(TextStyle style, Color color) {
    return style.copyWith(color: color);
  }

  static TextStyle withWeight(TextStyle style, FontWeight weight) {
    return style.copyWith(fontWeight: weight);
  }

  static TextTheme get lightTextTheme => textTheme.apply(
    bodyColor: AppColors.black,
    displayColor: AppColors.black,
  );

  static TextTheme get darkTextTheme => textTheme.apply(
    bodyColor: AppColors.white,
    displayColor: AppColors.white,
  );
}
