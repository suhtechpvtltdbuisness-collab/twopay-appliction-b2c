import 'package:flutter/material.dart';

enum AppThemeChoice { green, purple, dark }

/// Colours sampled from the Figma screens. Green is the designed theme;
/// purple and dark are variations of it.
class Palette extends ThemeExtension<Palette> {
  // Navy screens
  final Color navy, navyBg, mint, teal, line, backOnNavy, kicker, onNavySub;
  // White screens
  final Color surface, card, ink, inkGreen, muted, mutedGreen;
  final Color green, greenDeep, greenSoft, greenLine;

  const Palette({
    required this.navy,
    required this.navyBg,
    required this.mint,
    required this.teal,
    required this.line,
    required this.backOnNavy,
    required this.kicker,
    required this.onNavySub,
    required this.surface,
    required this.card,
    required this.ink,
    required this.inkGreen,
    required this.muted,
    required this.mutedGreen,
    required this.green,
    required this.greenDeep,
    required this.greenSoft,
    required this.greenLine,
  });

  static const orange = Color(0xFFF7A21B);
  static const peach = Color(0xFFFFF2E1);
  static const premium = Color(0xFFFDE8A2);
  static const premiumLine = Color(0xFFE0B94E);
  static const brown = Color(0xFF8A5A1E);

  static const greenTheme = Palette(
    navy: Color(0xFF102641),
    navyBg: Color(0xFFF4F8F7),
    mint: Color(0xFFE3F3ED),
    teal: Color(0xFF17644F),
    line: Color(0xFFD9E4E5),
    backOnNavy: Color(0xFF294561),
    kicker: Color(0xFFA9DCC9),
    onNavySub: Color(0xFFD3E3EE),
    surface: Colors.white,
    card: Colors.white,
    ink: Color(0xFF102641),
    inkGreen: Color(0xFF14301A),
    muted: Color(0xFF52677F),
    mutedGreen: Color(0xFF53665A),
    green: Color(0xFF237824),
    greenDeep: Color(0xFF216C2C),
    greenSoft: Color(0xFFEAF6EB),
    greenLine: Color(0xFFDAE8DC),
  );

  static const purpleTheme = Palette(
    navy: Color(0xFF2B1B47),
    navyBg: Color(0xFFF7F5FA),
    mint: Color(0xFFEFE8F8),
    teal: Color(0xFF5B3A8C),
    line: Color(0xFFE2DCEA),
    backOnNavy: Color(0xFF453363),
    kicker: Color(0xFFD3BEF2),
    onNavySub: Color(0xFFE2D8F0),
    surface: Colors.white,
    card: Colors.white,
    ink: Color(0xFF2B1B47),
    inkGreen: Color(0xFF241538),
    muted: Color(0xFF665A7A),
    mutedGreen: Color(0xFF665A7A),
    green: Color(0xFF6B3FA0),
    greenDeep: Color(0xFF5B3590),
    greenSoft: Color(0xFFF1EAF9),
    greenLine: Color(0xFFE3DAEE),
  );

  static const darkTheme = Palette(
    navy: Color(0xFF1B3556),
    navyBg: Color(0xFF0D1412),
    mint: Color(0xFF173129),
    teal: Color(0xFF6FD0B0),
    line: Color(0xFF2A3A37),
    backOnNavy: Color(0xFF2F4F76),
    kicker: Color(0xFFA9DCC9),
    onNavySub: Color(0xFFD3E3EE),
    surface: Color(0xFF0F1713),
    card: Color(0xFF17221D),
    ink: Color(0xFFEAF1F8),
    inkGreen: Color(0xFFEAF4EC),
    muted: Color(0xFF9FB1C4),
    mutedGreen: Color(0xFF9DB3A4),
    green: Color(0xFF2F9E3A),
    greenDeep: Color(0xFF1E5E29),
    greenSoft: Color(0xFF1B2E20),
    greenLine: Color(0xFF2A3D30),
  );

  static Palette of(AppThemeChoice choice) => switch (choice) {
    AppThemeChoice.green => greenTheme,
    AppThemeChoice.purple => purpleTheme,
    AppThemeChoice.dark => darkTheme,
  };

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) => t < 0.5 || other == null ? this : other;
}

extension PaletteContext on BuildContext {
  Palette get c => Theme.of(this).extension<Palette>()!;
}
