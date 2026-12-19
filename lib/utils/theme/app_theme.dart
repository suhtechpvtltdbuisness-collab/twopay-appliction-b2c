import 'package:flutter/material.dart';
import 'palette.dart';

class AppTheme {
  static const font = 'Inter';

  static ThemeData of(AppThemeChoice choice) {
    final p = Palette.of(choice);
    final dark = choice == AppThemeChoice.dark;
    final brightness = dark ? Brightness.dark : Brightness.light;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: font,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.green,
        brightness: brightness,
        primary: p.green,
        surface: p.surface,
      ),
      scaffoldBackgroundColor: p.surface,
      splashFactory: InkRipple.splashFactory,
      extensions: [p],
    );
  }
}

/// Text style shorthand, so screens can use the exact Figma sizes.
TextStyle ts(
  double size,
  FontWeight weight,
  Color color, {
  double? height,
  double spacing = 0,
}) => TextStyle(
  fontFamily: AppTheme.font,
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
  letterSpacing: spacing,
);

const w4 = FontWeight.w400;
const w5 = FontWeight.w500;
const w6 = FontWeight.w600;
const w7 = FontWeight.w700;
const w8 = FontWeight.w800;
