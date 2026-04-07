import 'package:flutter/material.dart';

/// Design system spacing values
/// Based on 4px base unit grid
class AppSpacing {
  AppSpacing._();

  // Base unit
  static const double unit = 4.0;

  // Named spacing tokens
  static const double xxs = 2.0;   // 0.5x
  static const double xs = 4.0;    // 1x
  static const double sm = 8.0;    // 2x
  static const double md = 16.0;   // 4x
  static const double lg = 24.0;   // 6x
  static const double xl = 32.0;   // 8x
  static const double xxl = 48.0;  // 12x
  static const double xxxl = 64.0; // 16x

  // Specific use cases
  static const double screenPadding = 20.0;
  static const double cardPadding = 16.0;
  static const double listItemSpacing = 12.0;
  static const double sectionSpacing = 24.0;
  static const double iconTextGap = 8.0;

  // EdgeInsets helpers
  static const EdgeInsets paddingXS = EdgeInsets.all(xs);
  static const EdgeInsets paddingSM = EdgeInsets.all(sm);
  static const EdgeInsets paddingMD = EdgeInsets.all(md);
  static const EdgeInsets paddingLG = EdgeInsets.all(lg);
  static const EdgeInsets paddingXL = EdgeInsets.all(xl);

  static const EdgeInsets paddingScreen = EdgeInsets.symmetric(horizontal: screenPadding);
  static const EdgeInsets paddingCard = EdgeInsets.all(cardPadding);

  static const EdgeInsets paddingHorizontalSM = EdgeInsets.symmetric(horizontal: sm);
  static const EdgeInsets paddingHorizontalMD = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets paddingHorizontalLG = EdgeInsets.symmetric(horizontal: lg);

  static const EdgeInsets paddingVerticalSM = EdgeInsets.symmetric(vertical: sm);
  static const EdgeInsets paddingVerticalMD = EdgeInsets.symmetric(vertical: md);
  static const EdgeInsets paddingVerticalLG = EdgeInsets.symmetric(vertical: lg);
}

/// Design system border radius values
class AppRadius {
  AppRadius._();

  static const double none = 0.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double full = 9999.0;
  static const double pill = 9999.0;  // Alias for full (pill shape)

  // BorderRadius helpers
  static const BorderRadius borderNone = BorderRadius.zero;
  static const BorderRadius borderXS = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius borderSM = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius borderMD = BorderRadius.all(Radius.circular(md));
  static const BorderRadius borderLG = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius borderXL = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius borderXXL = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius borderFull = BorderRadius.all(Radius.circular(full));

  // Top only radius
  static const BorderRadius borderTopMD = BorderRadius.only(
    topLeft: Radius.circular(md),
    topRight: Radius.circular(md),
  );
  static const BorderRadius borderTopLG = BorderRadius.only(
    topLeft: Radius.circular(lg),
    topRight: Radius.circular(lg),
  );
  static const BorderRadius borderTopXL = BorderRadius.only(
    topLeft: Radius.circular(xl),
    topRight: Radius.circular(xl),
  );
}

/// Design system shadow values
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> none = [];

  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x0D000000),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> xl = [
    BoxShadow(
      color: Color(0x1F000000),
      blurRadius: 24,
      offset: Offset(0, 12),
    ),
  ];

  // Elevation shadows (Material 3 style)
  static const List<BoxShadow> elevation1 = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> elevation2 = [
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> elevation3 = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  // Colored shadows
  static List<BoxShadow> colored(Color color, {double blur = 16, double opacity = 0.3}) {
    return [
      BoxShadow(
        color: color.withValues(alpha: opacity),
        blurRadius: blur,
        offset: const Offset(0, 4),
      ),
    ];
  }

  // Primary colored shadow
  static const List<BoxShadow> primaryShadow = [
    BoxShadow(
      color: Color(0x4D00522C),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  // Accent colored shadow
  static const List<BoxShadow> accentShadow = [
    BoxShadow(
      color: Color(0x4DF5A623),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];
}
