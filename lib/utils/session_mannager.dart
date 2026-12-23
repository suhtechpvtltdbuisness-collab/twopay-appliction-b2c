import '../constants/app_keys.dart';
import '../roots/routes.dart';
import '../services/sharedpreferences_service.dart';
import '../utils/logger.dart';

class SessionManager {
  static bool _isLoggingOut = false;

  /// Bumped on every logout so providers can drop the previous user's data.
  static void Function()? onLogout;

  static Future<void> forceLogout() async {
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    appLog("🚪 Force logout triggered");

    try {
      final prefs = await SharedPreferencesService.getInstance();
      // Theme and onboarding choices belong to the device, not the account.
      for (final key in [
        AppKeys.token,
        AppKeys.refreshToken,
        AppKeys.user,
        AppKeys.userData,
        AppKeys.isLogin,
      ]) {
        await prefs.remove(key);
      }
      onLogout?.call();
      AppRoutes.navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.welcome,
        (_) => false,
      );
    } finally {
      _isLoggingOut = false;
    }
  }
}
