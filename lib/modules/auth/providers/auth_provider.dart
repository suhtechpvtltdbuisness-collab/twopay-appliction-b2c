import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_keys.dart';
import '../../../services/network_exceptions.dart';
import '../../../services/sharedpreferences_service.dart';
import '../../../utils/session_mannager.dart';
import '../repository/auth_repository.dart';
import '../../profile/repository/profile_repository.dart';
import '../../../core/responses/otp_response.dart';
import '../models/requests/logout_request.dart';
import '../models/requests/send_otp_request.dart';
import '../models/requests/verify_otp_request.dart';
import '../../profile/models/requests/update_profile_request.dart';

class AuthNotifier extends Notifier<String?> {
  @override
  String? build() {
    SessionManager.onLogout = () => state = null;
    return null;
  }

  Future<String?> restore() async {
    final prefs = await SharedPreferencesService.getInstance();
    final signedIn = prefs.getBool(AppKeys.isLogin) == true &&
        (prefs.getString(AppKeys.refreshToken) ?? '').isNotEmpty;
    return state = signedIn ? prefs.getString(AppKeys.user) : null;
  }

  Future<OtpResponse> sendOtp(String mobile) => ref.read(authRepositoryProvider).sendOtp(SendOtpRequest(mobile));

  Future<void> verify(OtpResponse request, String mobile, String otp, {String name = ''}) async {
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.verifyOtp(
      VerifyOtpRequest(requestId: request.requestId, otp: otp),
    );
    final prefs = await SharedPreferencesService.getInstance();
    await prefs.setString(AppKeys.user, mobile);
    await prefs.setBool(AppKeys.isLogin, true);
    state = mobile;
    if (name.isNotEmpty && result.user.name.isEmpty) {
      final parts = name.trim().split(RegExp(r'\s+'));
      try {
        await ref.read(profileRepositoryProvider).updateProfile(
          UpdateProfileRequest(firstName: parts.first, lastName: parts.skip(1).join(' ')),
        );
      } on NetworkException {
        // Signed in already; the name can be added from the profile screen.
      }
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.refreshToken) ?? '';
    try {
      if (token.isNotEmpty) await ref.read(authRepositoryProvider).logout(LogoutRequest(token));
    } on NetworkException {
      // Ignore the error and proceed with logout.
    }
    await SessionManager.forceLogout();
  }
}

final authProvider = NotifierProvider<AuthNotifier, String?>(AuthNotifier.new);
