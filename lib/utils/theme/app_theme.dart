import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import 'app_text_size.dart';

/// Must be read inside a [Sizer] builder, because the sizes use `.sp`.
class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.navy,
      tertiary: AppColors.sun,
      surface: AppColors.white,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = _textTheme(base.textTheme);
    OutlineInputBorder border(Color c, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c, width: width),
        );
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bgColor,
      textTheme: text,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.soft,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: text.bodyMedium?.copyWith(color: AppColors.hintTextGrey),
        errorStyle: text.bodySmall?.copyWith(color: AppColors.errorRed),
        prefixIconColor: AppColors.primary,
        border: border(AppColors.line),
        enabledBorder: border(AppColors.line),
        focusedBorder: border(AppColors.primary, 1.6),
        errorBorder: border(AppColors.errorRed),
        focusedErrorBorder: border(AppColors.errorRed, 1.6),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: text.labelLarge),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: AppColors.transparent,
        indicatorColor: AppColors.lightestPrimary,
        height: 72,
        labelTextStyle: WidgetStatePropertyAll(text.labelSmall),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.white,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }

  /// Poppins, with every Material style kept inside the 13.sp - 18.sp range so
  /// built-in widgets (list tiles, date picker, snackbars) follow it too.
  static TextTheme _textTheme(TextTheme base) {
    final g = GoogleFonts.poppinsTextTheme();
    TextStyle? p(
      TextStyle? b,
      TextStyle? f,
      double size, [
      FontWeight? weight,
    ]) => b
        ?.merge(f)
        .copyWith(
          color: AppColors.ink,
          fontSize: size,
          fontWeight: weight,
          letterSpacing: 0,
        );
    final xl = AppTextSize.xl, lg = AppTextSize.lg, md = AppTextSize.md;
    final sm = AppTextSize.sm, xs = AppTextSize.xs;
    const bold = FontWeight.w700, semi = FontWeight.w600;
    return base.copyWith(
      displayLarge: p(base.displayLarge, g.displayLarge, xl, bold),
      displayMedium: p(base.displayMedium, g.displayMedium, xl, bold),
      displaySmall: p(base.displaySmall, g.displaySmall, xl, bold),
      headlineLarge: p(base.headlineLarge, g.headlineLarge, xl, bold),
      headlineMedium: p(base.headlineMedium, g.headlineMedium, xl, bold),
      headlineSmall: p(base.headlineSmall, g.headlineSmall, xl, semi),
      titleLarge: p(base.titleLarge, g.titleLarge, xl, semi),
      titleMedium: p(base.titleMedium, g.titleMedium, lg, semi),
      titleSmall: p(base.titleSmall, g.titleSmall, md, semi),
      bodyLarge: p(base.bodyLarge, g.bodyLarge, md),
      bodyMedium: p(base.bodyMedium, g.bodyMedium, sm),
      bodySmall: p(base.bodySmall, g.bodySmall, xs),
      labelLarge: p(base.labelLarge, g.labelLarge, md, semi),
      labelMedium: p(base.labelMedium, g.labelMedium, sm),
      labelSmall: p(base.labelSmall, g.labelSmall, xs),
    );
  }
}
