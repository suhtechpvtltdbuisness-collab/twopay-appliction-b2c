import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/providers.dart';
import '../../roots/routes.dart';
import '../../services/sharedpreferences_service.dart';
import '../../widgets/brand.dart';
import '../../widgets/ui.dart';
import '../auth/providers/auth_provider.dart';
import 'onboarding_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    final minimum = Future<void>.delayed(const Duration(milliseconds: 1500));
    await ref.read(themeProvider.notifier).restore();
    final user = await ref.read(authProvider.notifier).restore();
    final prefs = await SharedPreferencesService.getInstance();
    await minimum;
    if (!mounted) return;
    final next = user != null
        ? AppRoutes.home
        : prefs.getBool(OnboardingScreen.seenKey) == true
        ? AppRoutes.welcome
        : AppRoutes.onboarding;
    Navigator.pushReplacementNamed(context, next);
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
