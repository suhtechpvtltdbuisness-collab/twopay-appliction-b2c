import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responses/otp_response.dart';
import '../models/requests/resend_otp_request.dart';
import 'auth_provider.dart';
import '../repository/auth_repository.dart';
import '../screens/otp_screen.dart';
import '../../../roots/routes.dart';
import '../../../services/network_exceptions.dart';
import '../../../utils/ui_actions.dart';

class OtpState {
  final OtpResponse request;

  /// Seconds until the server accepts another resend.
  final int wait;
  final bool verifying, resending;

  /// True once a new code has been sent from this screen.
  final bool resent;

  const OtpState({
    required this.request,
    required this.wait,
    this.verifying = false,
    this.resending = false,
    this.resent = false,
  });

  bool get busy => verifying || resending;

  OtpState copyWith({OtpResponse? request, int? wait, bool? verifying, bool? resending, bool? resent}) => OtpState(
    request: request ?? this.request,
    wait: wait ?? this.wait,
    verifying: verifying ?? this.verifying,
    resending: resending ?? this.resending,
    resent: resent ?? this.resent,
  );
}

class OtpNotifier extends Notifier<OtpState> {
  OtpNotifier(this.args);
  final OtpArgs args;
  Timer? _timer;

  @override
  OtpState build() {
    ref.onDispose(() => _timer?.cancel());
    _countDown();
    return OtpState(request: args.request, wait: args.request.resendAfter);
  }

  void _countDown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (state.wait <= 1) t.cancel();
      if (state.wait > 0) state = state.copyWith(wait: state.wait - 1);
    });
  }

  /// Returns false when the server refused the code, so it has to be retyped.
  /// Other failures, such as no connection, keep it for another try.
  Future<bool> verify(String otp) async {
    if (state.busy) return true;
    state = state.copyWith(verifying: true);
    var refused = false;
    final ok = await guard(ref, () async {
      try {
        await ref.read(authProvider.notifier).verify(state.request, args.mobile, otp, name: args.name);
      } on NetworkException catch (e) {
        refused = const [400, 401, 422].contains(e.status);
        rethrow;
      }
    });
    if (!ref.mounted) return true;
    state = state.copyWith(verifying: false);
    if (ok) appNavigator.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    return !refused;
  }

  Future<void> resend() async {
    if (state.busy || state.wait > 0) return;
    state = state.copyWith(resending: true, resent: false);
    await guard(ref, () async {
      final next = await ref.read(authRepositoryProvider).resendOtp(ResendOtpRequest(state.request.requestId));
      if (!ref.mounted) return;
      state = state.copyWith(request: next, wait: next.resendAfter, resent: true);
      _countDown();
      toast('A new OTP has been sent');
    });
    if (ref.mounted) state = state.copyWith(resending: false);
  }
}

final otpProvider = NotifierProvider.autoDispose.family<OtpNotifier, OtpState, OtpArgs>(OtpNotifier.new);
