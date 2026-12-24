import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../onboarding_screen.dart';
import '../../../roots/routes.dart';
import '../../../services/sharedpreferences_service.dart';
import '../../../utils/theme/theme_provider.dart';
import '../../../utils/ui_actions.dart';

/// Decides where the app goes on start and after onboarding.
class SplashNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> boot() async {
    final minimum = Future<void>.delayed(const Duration(milliseconds: 1500));
    await ref.read(themeProvider.notifier).restore();
    final user = await ref.read(authProvider.notifier).restore();
    final prefs = await SharedPreferencesService.getInstance();
    await minimum;
    final next = user != null
        ? AppRoutes.home
        : prefs.getBool(OnboardingScreen.seenKey) == true
        ? AppRoutes.welcome
        : AppRoutes.onboarding;
    appNavigator.pushReplacementNamed(next);
  }

  Future<void> finishOnboarding([String route = AppRoutes.welcome]) async {
    final prefs = await SharedPreferencesService.getInstance();
    await prefs.setBool(OnboardingScreen.seenKey, true);
    appNavigator.pushReplacementNamed(route);
  }
}

final splashProvider = NotifierProvider<SplashNotifier, void>(SplashNotifier.new);
