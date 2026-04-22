import 'package:flutter/material.dart';

@immutable
class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFF00522C);
  static const Color primaryLight = Color(0xFF1A6B45);
  static const Color primaryDark = Color(0xFF003D20);

  static const Color secondary = Color(0xFF009B53);
  static const Color secondaryLight = Color(0xFF33AF75);
  static const Color secondaryDark = Color(0xFF007A42);

  static const Color accent = Color(0xFFF5A623);
  static const Color accentLight = Color(0xFFF7B84D);
  static const Color accentDark = Color(0xFFD4901F);

  static const Color success = Color(0xFF27AE60);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);

  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color transparent = Colors.transparent;
  static const MaterialColor grey = Colors.grey;

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD700), Color(0xFFFFA500), Color(0xFFFF8C00)],
  );

  static LinearGradient overlay({required bool isDark}) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: isDark
        ? [transparent, const Color(0xCC000000)]
        : [const Color(0x00FFFFFF), const Color(0xCCFFFFFF)],
  );
}
