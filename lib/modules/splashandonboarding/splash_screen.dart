import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/brand.dart';
import '../../widgets/ui.dart';
import 'providers/splash_provider.dart';
import '../../utils/theme/app_theme.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(splashProvider.notifier).boot());
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: const Color(0xFF081D45),
      body: Stack(
        children: [
          Align(
            alignment: const Alignment(0, -0.425),
            child: const TwoPayLogo(width: 274),
          ),
          Align(
            alignment: const Alignment(0, 0.08),
            child: Text(
              'Pay, book and\nrecharge in one place',
              textAlign: TextAlign.center,
              style: ts(15, w4, Colors.white, height: 1.2),
            ),
          ),
        ],
      ),
    ),
  );
}
