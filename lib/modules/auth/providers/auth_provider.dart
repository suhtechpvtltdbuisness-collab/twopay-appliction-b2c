import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_keys.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../services/network_exceptions.dart';
import '../../../services/sharedpreferences_service.dart';
import '../../../utils/session_mannager.dart';

/// Holds the logged-in mobile number, or null when logged out.
class AuthNotifier extends Notifier<String?> {
  @override
  String? build() {
    // Also covers a session the server ended.
    SessionManager.onLogout = () => state = null;
    return null;
  }

  Future<String?> restore() async {
    final prefs = await SharedPreferencesService.getInstance();
    final signedIn = prefs.getBool(AppKeys.isLogin) == true &&
        (prefs.getString(AppKeys.refreshToken) ?? '').isNotEmpty;
    return state = signedIn ? prefs.getString(AppKeys.user) : null;
  }

  Future<OtpRequest> sendOtp(String mobile) => ref.read(repositoryProvider).sendOtp(mobile);

  /// Signs in. [name] is saved for a customer signing up.
  Future<void> verify(OtpRequest request, String mobile, String otp, {String name = ''}) async {
    final repository = ref.read(repositoryProvider);
    final result = await repository.verifyOtp(request.requestId, otp);
    final prefs = await SharedPreferencesService.getInstance();
    await prefs.setString(AppKeys.user, mobile);
    await prefs.setBool(AppKeys.isLogin, true);
    state = mobile;
    if (name.isNotEmpty && result.user.name.isEmpty) {
      final parts = name.trim().split(RegExp(r'\s+'));
      try {
        await repository.updateProfile(firstName: parts.first, lastName: parts.skip(1).join(' '));
      } on ApiException {
        // Signed in already; the name can be added from the profile screen.
      }
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.refreshToken) ?? '';
    try {
      if (token.isNotEmpty) await ref.read(repositoryProvider).logout(token);
    } on ApiException {
      // The device signs out even when the server cannot be reached.
    }
    await SessionManager.forceLogout();
  }
}

final authProvider = NotifierProvider<AuthNotifier, String?>(AuthNotifier.new);
