import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_keys.dart';
import '../../../services/sharedpreferences_service.dart';
import '../../../utils/session_mannager.dart';

/// Holds the logged-in mobile number, or null when logged out.
///
/// Mock OTP flow. Replace the bodies of [sendOtp] / [verify] with
/// ApiService.dio calls (ApiConstants.sendOtp / verifyOtp) once the API
/// contract is known.
class AuthNotifier extends Notifier<String?> {
  static const String mockOtp = '123456';

  @override
  String? build() => null;

  Future<String?> restore() async {
    final prefs = await SharedPreferencesService.getInstance();
    state = prefs.getBool(AppKeys.isLogin) == true
        ? prefs.getString(AppKeys.user)
        : null;
    return state;
  }

  Future<void> sendOtp(String mobile) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  Future<bool> verify(String mobile, String otp) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (otp != mockOtp) return false;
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
