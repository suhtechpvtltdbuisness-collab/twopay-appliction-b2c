import 'package:flutter/material.dart';
import '../constants/app_images.dart';

class TwoPayLogo extends StatelessWidget {
  final double width;
  const TwoPayLogo({super.key, required this.width});

  @override
  Widget build(BuildContext context) => Image.asset(
    AppImages.logo,
    width: width,
    filterQuality: FilterQuality.medium,
    semanticLabel: 'TwoPay',
  );
}
