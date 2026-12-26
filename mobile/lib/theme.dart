import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'models.dart';

class LovePalette {
  const LovePalette({
    required this.bg,
    required this.bg2,
    required this.ink,
    required this.muted,
    required this.card,
    required this.cardSolid,
    required this.line,
    required this.pink,
    required this.pink2,
    required this.pinkDeep,
    required this.nav,
    required this.input,
    required this.shadow,
  });

  final Color bg;
  final Color bg2;
  final Color ink;
  final Color muted;
  final Color card;
  final Color cardSolid;
  final Color line;
  final Color pink;
  final Color pink2;
  final Color pinkDeep;
  final Color nav;
  final Color input;
  final Color shadow;

  static const dark = LovePalette(
    bg: Color(0xFF120816),
    bg2: Color(0xFF1B0D24),
    ink: Color(0xFFF8EEF6),
    muted: Color(0xFFC9B4C8),
    card: Color(0xE61C0E24),
    cardSolid: Color(0xFF24142C),
    line: Color(0x24FFD6EC),
    pink: Color(0xFFFF4FA3),
    pink2: Color(0xFFFF7AB8),
    pinkDeep: Color(0xFFD81B78),
    nav: Color(0xD1100814),
    input: Color(0x0FFFFFFF),
    shadow: Color(0x7308020C),
  );

  static const light = LovePalette(
    bg: Color(0xFFFFF6FA),
    bg2: Color(0xFFFFEAF3),
    ink: Color(0xFF3A2433),
    muted: Color(0xFF8A6578),
    card: Color(0xDBFFFFFF),
    cardSolid: Color(0xFFFFFFFF),
    line: Color(0x1FD81B78),
    pink: Color(0xFFE83D8F),
    pink2: Color(0xFFFF6AAF),
    pinkDeep: Color(0xFFC2186A),
    nav: Color(0xEBFFFFFF),
    input: Color(0x0FE83D8F),
    shadow: Color(0x1FC45082),
  );

  static LovePalette of(LoveTheme theme) =>
      theme == LoveTheme.light ? light : dark;
}

class LoveFonts {
  static TextStyle sans({
    double size = 15,
    FontWeight weight = FontWeight.w500,
    Color? color,
    double? height,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: 'Outfit',
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', _wght(weight))],
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle serif({
    double size = 32,
    FontWeight weight = FontWeight.w600,
    Color? color,
    double height = 1.05,
  }) {
    return TextStyle(
      fontFamily: 'CormorantGaramond',
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', _wght(weight))],
      color: color,
      height: height,
    );
  }

  static TextStyle script({
    double size = 34,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: 'GreatVibes',
      fontSize: size,
      color: color,
      height: 1.1,
    );
  }

  static double _wght(FontWeight weight) {
    return switch (weight) {
      FontWeight.w400 => 400,
      FontWeight.w500 => 500,
      FontWeight.w600 => 600,
      FontWeight.w700 => 700,
      _ => 500,
    };
  }
}

ThemeData loveThemeData(LoveTheme theme) {
  final palette = LovePalette.of(theme);
  final brightness =
      theme == LoveTheme.light ? Brightness.light : Brightness.dark;
  return ThemeData(
    brightness: brightness,
    useMaterial3: true,
    scaffoldBackgroundColor: palette.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.pink,
      brightness: brightness,
      primary: palette.pink,
      surface: palette.cardSolid,
    ),
    textTheme: TextTheme(
      bodyMedium: LoveFonts.sans(color: palette.ink),
      bodyLarge: LoveFonts.sans(size: 16, color: palette.ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.input,
      hintStyle: LoveFonts.sans(color: palette.muted),
      labelStyle: LoveFonts.sans(size: 13, color: palette.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: palette.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: palette.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: palette.pink),
      ),
    ),
  );
}

SystemUiOverlayStyle overlayFor(LoveTheme theme) {
  return theme == LoveTheme.light
      ? SystemUiOverlayStyle.dark
      : SystemUiOverlayStyle.light;
}
