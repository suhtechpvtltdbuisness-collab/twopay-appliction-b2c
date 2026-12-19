import '../roots/routes.dart';
import '../services/sharedpreferences_service.dart';
import '../utils/logger.dart';

class SessionManager {
  static bool _isLoggingOut = false;

  static Future<void> forceLogout() async {
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    appLog("🚪 Force logout triggered");

    try {
      final prefs = await SharedPreferencesService.getInstance();
      await prefs.clear();
      AppRoutes.navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.welcome,
        (_) => false,
      );
    } finally {
      _isLoggingOut = false;
    }
  }
}
