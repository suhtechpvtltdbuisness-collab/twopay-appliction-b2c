import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_keys.dart';
import '../../../data/providers.dart';
import '../../../services/sharedpreferences_service.dart';
import '../../../utils/session_mannager.dart';

/// Holds the logged-in mobile number, or null when logged out.
class AuthNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  Future<String?> restore() async {
    final prefs = await SharedPreferencesService.getInstance();
    state = prefs.getBool(AppKeys.isLogin) == true
        ? prefs.getString(AppKeys.user)
        : null;
    return state;
  }

  Future<void> sendOtp(String mobile) =>
      ref.read(repositoryProvider).sendOtp(mobile);

  Future<bool> verify(String mobile, String otp) async {
    final ok = await ref.read(repositoryProvider).verifyOtp(mobile, otp);
    if (!ok) return false;
    final prefs = await SharedPreferencesService.getInstance();
    await prefs.setString(AppKeys.token, 'mock-token-$mobile');
    await prefs.setString(AppKeys.user, mobile);
    await prefs.setBool(AppKeys.isLogin, true);
    state = mobile;
    return true;
  }

  Future<void> logout() async {
    state = null;
    await SessionManager.forceLogout();
  }
}

final authProvider = NotifierProvider<AuthNotifier, String?>(AuthNotifier.new);
