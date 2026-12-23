import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/network_exceptions.dart';
import '../../../roots/routes.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import '../providers/auth_provider.dart';
import 'otp_screen.dart';

/// Login (white header) and Sign up (navy header), as designed.
class LoginScreen extends ConsumerStatefulWidget {
  final bool signUp;
  const LoginScreen({super.key, this.signUp = false});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late bool _signUp = widget.signUp;
  String _name = '';
  String _mobile = '';
  bool _loading = false;

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    if (_signUp && _name.isEmpty) return showMessage(context, 'Enter your full name');
    if (!isValidMobile(_mobile)) {
      return showMessage(context, 'Enter a valid 10-digit mobile number');
    }
    setState(() => _loading = true);
    final mobile = mobileDigits(_mobile);
    try {
      final request = await ref.read(authProvider.notifier).sendOtp(mobile);
      if (!mounted) return;
      Navigator.pushNamed(
        context,
        AppRoutes.otp,
        arguments: OtpArgs(request: request, mobile: mobile, name: _signUp ? _name : ''),
      );
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _field(String label, String value, ValueChanged<String> onChanged, {bool mobile = false}) => InputCard(
    key: ValueKey(label),
    label: label,
    initial: value,
    mobile: mobile,
    keyboard: TextInputType.name,
    onChanged: onChanged,
    labelStyle: ts(11, w7, context.c.teal),
    valueStyle: ts(16, w7, context.c.ink),
    padding: const EdgeInsets.fromLTRB(12, 9, 12, 14),
  );

  Widget _segment(String label, bool selected, VoidCallback onTap) => Expanded(
    child: Semantics(
      selected: selected,
      child: Tap(
        onTap: onTap,
        color: selected ? context.c.navy : Colors.transparent,
        radius: 11,
        child: SizedBox(
          height: 40,
          child: Center(child: Text(label, style: ts(14, w6, selected ? Colors.white : context.c.teal))),
        ),
      ),
    ),
  );

  List<Widget> _form() => [
    Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: context.c.mint, borderRadius: BorderRadius.circular(13)),
      child: Row(
        children: [
          _segment('Login', !_signUp, () => setState(() => _signUp = false)),
          _segment('Sign up', _signUp, () => setState(() => _signUp = true)),
        ],
      ),
    ),
    const SizedBox(height: 19),
    if (_signUp) _field('FULL NAME', _name, (v) => _name = v),
    _field('MOBILE NUMBER', _mobile, (v) => _mobile = v, mobile: true),
    Text('By continuing you accept the Terms and Privacy Policy.', style: ts(12, w6, context.c.muted)),
    const SizedBox(height: 14),
    TpButton('Send OTP', arrow: true, loading: _loading, onTap: _send),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (_signUp) {
      return NavyPage(
        kicker: 'ACCOUNT',
        title: 'Create your account',
        subtitle: 'Sign up with your mobile number.',
        background: c.surface,
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
        children: _form(),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          children: [
            Row(
              children: [
                const PaleBackButton(),
                const SizedBox(width: 17),
                Expanded(child: Text('ACCOUNT', style: ts(10, w7, c.green, spacing: 1.6))),
                const SquareIcon(TpIcons.user),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 28, 0, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Log in', style: ts(30, w7, c.inkGreen, height: 1.25)),
                  const SizedBox(height: 8),
                  Text('Welcome back', style: ts(14, w4, c.mutedGreen)),
                ],
              ),
            ),
            ..._form(),
          ],
        ),
      ),
    );
  }
}
