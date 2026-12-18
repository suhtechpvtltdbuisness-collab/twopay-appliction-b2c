import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class SnackbarUtil {
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void showSuccess(String title, String message) =>
      _show(title, message, AppColors.successGreen);

  static void showError(String title, String message) =>
      _show(title, message, AppColors.errorRed);

  static void _show(String title, String message, Color color) {
    messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
          content: Builder(
            builder: (context) {
              final text = Theme.of(context).textTheme;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: text.titleSmall?.copyWith(color: AppColors.white),
                  ),
                  Text(
                    message,
                    style: text.bodyMedium?.copyWith(color: AppColors.white),
                  ),
                ],
              );
            },
          ),
        ),
      );
  }
}
