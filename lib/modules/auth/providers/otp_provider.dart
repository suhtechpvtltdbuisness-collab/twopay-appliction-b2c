import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responses/otp_response.dart';
import '../models/requests/resend_otp_request.dart';
import 'auth_provider.dart';
import '../repository/auth_repository.dart';
import '../screens/otp_screen.dart';
import '../../../roots/routes.dart';
import '../../../utils/ui_actions.dart';

typedef OtpState = ({OtpResponse request, int wait, bool loading});

class OtpNotifier extends Notifier<OtpState> {
  OtpNotifier(this.args);
  final OtpArgs args;
  Timer? _timer;

  @override
  OtpState build() {
    ref.onDispose(() => _timer?.cancel());
    _countDown();
    return (request: args.request, wait: args.request.resendAfter, loading: false);
  }

  /// The server refuses a resend until this has passed.
  void _countDown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (state.wait <= 1) t.cancel();
      state = (request: state.request, wait: state.wait - 1, loading: state.loading);
    });
  }

  void _loading(bool value) => state = (request: state.request, wait: state.wait, loading: value);

  Future<void> verify(String otp) async {
    _loading(true);
    final ok = await guard(
      ref,
      () => ref.read(authProvider.notifier).verify(state.request, args.mobile, otp, name: args.name),
    );
    if (!ref.mounted) return;
    _loading(false);
    if (ok) appNavigator.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
  }

  Future<void> resend() => guard(ref, () async {
    final next = await ref.read(authRepositoryProvider).resendOtp(ResendOtpRequest(state.request.requestId));
    if (!ref.mounted) return;
    state = (request: next, wait: next.resendAfter, loading: state.loading);
    _countDown();
    toast('A new OTP has been sent');
  });
}

final otpProvider = NotifierProvider.autoDispose.family<OtpNotifier, OtpState, OtpArgs>(OtpNotifier.new);
