import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import '../providers/login_provider.dart';

/// Login (white header) and Sign up (navy header), as designed.
class LoginScreen extends ConsumerStatefulWidget {
  final bool signUp;
  const LoginScreen({super.key, this.signUp = false});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  Widget _field(String label, String value, ValueChanged<String> onChanged, {String hint = '', bool mobile = false}) => InputCard(
    key: ValueKey(label),
    label: label,
    hint: hint,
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

  List<Widget> _form() {
    final state = ref.watch(loginProvider(widget.signUp));
    final form = ref.read(loginProvider(widget.signUp).notifier);
    return [
    Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: context.c.mint, borderRadius: BorderRadius.circular(13)),
      child: Row(
        children: [
          _segment('Login', !state.signUp, () => form.setSignUp(false)),
          _segment('Sign up', state.signUp, () => form.setSignUp(true)),
        ],
      ),
    ),
    const SizedBox(height: 19),
    if (state.signUp) _field('FULL NAME', form.name, (v) => form.name = v, hint: 'Rahul Sharma'),
    _field('MOBILE NUMBER', form.mobile, (v) => form.mobile = v, mobile: true),
    Text('By continuing you accept the Terms and Privacy Policy.', style: ts(12, w6, context.c.muted)),
    const SizedBox(height: 14),
    TpButton('Send OTP', arrow: true, loading: state.loading, onTap: form.sendOtp),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (ref.watch(loginProvider(widget.signUp)).signUp) {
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
