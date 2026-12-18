import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_images.dart';

/// Shows assets/logo/logo.png, falling back to an icon if the file is missing.
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppImages.logo,
      height: size,
      errorBuilder: (_, _, _) =>
          Icon(Icons.payments_rounded, size: size, color: AppColors.sun),
    );
  }
}
