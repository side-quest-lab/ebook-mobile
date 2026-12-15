import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const paper = Color(0xfff7f3eb);
const surface = Color(0xfffffcf6);
const inset = Color(0xffeee9de);
const line = Color(0xffd8d1c5);
const ink = Color(0xff242a23);
const forest = Color(0xff31573f);
const forestPressed = Color(0xff254331);
const forestDeep = Color(0xff1f3a29);
const sage = Color(0xffdfe8da);
const starGold = Color(0xffe09f24);
const muted = Color(0xff595e53);
const controlLine = Color(0xff837a6d);
const errorInk = Color(0xff982f32);
const errorSurface = Color(0xfff8e5e3);
const amber = Color(0xff854811);
const amberSurface = Color(0xfff8e9d4);
const pressDuration = Duration(milliseconds: 120);
const screenDuration = Duration(milliseconds: 300);

const headingStyle = TextStyle(
  fontWeight: FontWeight.w700,
  fontVariations: [FontVariation.weight(700)],
  color: ink,
  fontSize: 30,
  letterSpacing: -0.75,
  height: 1.13,
);

void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Inter',
    ], await rootBundle.loadString('assets/fonts/Inter-OFL.txt'));
  });
}

ThemeData appTheme({bool reduceMotion = false}) {
  const corners = BorderRadius.all(Radius.circular(14));
  const buttonShape = RoundedRectangleBorder(borderRadius: corners);
  const buttonText = TextStyle(fontSize: 14, fontWeight: FontWeight.w700);
  final buttonDuration = reduceMotion ? Duration.zero : pressDuration;
  final splash = reduceMotion ? NoSplash.splashFactory : null;
  const inputBorder = OutlineInputBorder(
    borderRadius: corners,
    borderSide: BorderSide(color: controlLine),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: const ColorScheme.light(
      primary: forest,
      onPrimary: Colors.white,
      primaryContainer: sage,
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: muted,
      outline: controlLine,
      error: errorInk,
    ),
    scaffoldBackgroundColor: paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: paper,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: const InputDecorationThemeData(
      filled: true,
      fillColor: inset,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: corners,
        borderSide: BorderSide(color: forest, width: 2),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      errorMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style:
          FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: buttonShape,
            textStyle: buttonText,
            animationDuration: buttonDuration,
            splashFactory: splash,
          ).copyWith(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) return null;
              return states.contains(WidgetState.pressed)
                  ? forestPressed
                  : forest;
            }),
          ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        backgroundColor: surface,
        shape: buttonShape,
        side: const BorderSide(color: forest),
        textStyle: buttonText,
        animationDuration: buttonDuration,
        splashFactory: splash,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: buttonText.copyWith(decoration: TextDecoration.underline),
        animationDuration: buttonDuration,
        splashFactory: splash,
      ),
    ),
    cardTheme: const CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: line),
      ),
    ),
  );
}
