import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import '../screens/otp_screen.dart';
import '../../../roots/routes.dart';
import '../../../utils/ui_actions.dart';
import '../../../widgets/input_card.dart';

class LoginNotifier extends Notifier<({bool signUp, bool loading})> {
  LoginNotifier(this.startWithSignUp);
  final bool startWithSignUp;

  String name = '';
  String mobile = '';

  @override
  ({bool signUp, bool loading}) build() => (signUp: startWithSignUp, loading: false);

  void setSignUp(bool value) => state = (signUp: value, loading: state.loading);

  void _loading(bool value) => state = (signUp: state.signUp, loading: value);

  Future<void> sendOtp() async {
    hideKeyboard();
    if (state.signUp && name.isEmpty) return toast('Enter your full name');
    if (!isValidMobile(mobile)) return toast('Enter a valid 10-digit mobile number');
    _loading(true);
    final number = mobileDigits(mobile);
    await guard(ref, () async {
      final request = await ref.read(authProvider.notifier).sendOtp(number);
      if (!ref.mounted) return;
      appNavigator.pushNamed(
        AppRoutes.otp,
        arguments: OtpArgs(request: request, mobile: number, name: state.signUp ? name : ''),
      );
    });
    if (ref.mounted) _loading(false);
  }
}

final loginProvider = NotifierProvider.autoDispose.family<LoginNotifier, ({bool signUp, bool loading}), bool>(
  LoginNotifier.new,
);
