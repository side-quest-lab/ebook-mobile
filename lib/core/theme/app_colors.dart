import 'package:flutter/material.dart';

@immutable
class AppColors {
  const AppColors._();

  static const MaterialColor primary = MaterialColor(0xFF00BC7D, {
    50:  Color(0xFFEAFFF5),
    100: Color(0xFFCDFEE5),
    200: Color(0xFFA0FAD0),
    300: Color(0xFF63F2B9),
    400: Color(0xFF25E29C),
    500: Color(0xFF00BC7D),
    600: Color(0xFF00A470),
    700: Color(0xFF00835D),
    800: Color(0xFF00674A),
    900: Color(0xFF00553E),
    950: Color(0xFF003024),
  });

  static const Color primaryLight = Color(0xFF25E29C);
  static const Color primaryDark = Color(0xFF00A470);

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
