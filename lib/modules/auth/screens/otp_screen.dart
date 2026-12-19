import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/demo_data.dart';
import '../../../roots/routes.dart';
import '../../../widgets/ui.dart';
import '../providers/auth_provider.dart';

/// Two designed states: empty (white header) and code entered (navy header).
class OtpScreen extends ConsumerStatefulWidget {
  final String mobile;
  const OtpScreen({super.key, required this.mobile});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otp = TextEditingController();
  final _focus = FocusNode();
  bool _loading = false;

  @override
  void dispose() {
    _otp.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    setState(() => _loading = true);
    final ok = await ref.read(authProvider.notifier).verify(widget.mobile, _otp.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
    } else {
      showMessage(context, 'Incorrect code. The demo code is $demoOtp.');
    }
  }

  Widget _boxes() {
    final c = context.c;
    final code = _otp.text;
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 11, 15, 17),
      decoration: BoxDecoration(color: c.mint, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('6-DIGIT VERIFICATION CODE', style: ts(10, w7, c.teal)),
          const SizedBox(height: 15),
          Stack(
            children: [
              // Invisible field that receives typing and autofill.
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: _otp,
                    focusNode: _focus,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _focus.requestFocus,
                child: Row(
                  children: [
                    for (var i = 0; i < 6; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: Container(
                          height: 45,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.card,
                            border: Border.all(color: c.line),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(i < code.length ? code[i] : '–', style: ts(16, w7, c.ink)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (_otp.text.length == 6) {
      return NavyPage(
        kicker: 'ACCOUNT',
        title: 'Verify your number',
        subtitle: 'Demo code entered · ready to verify.',
        background: c.surface,
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        children: [
          _boxes(),
          const SizedBox(height: 22),
          TpButton('Verify and continue', arrow: true, loading: _loading, onTap: _verify),
        ],
      );
    }
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 0, 17, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const PaleBackButton(),
                      const SizedBox(width: 20),
                      Text('ACCOUNT', style: ts(10, w7, c.green, spacing: 1.6)),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Verify your number', style: ts(30, w7, c.inkGreen)),
                        ),
                      ),
                      const SizedBox(width: 11),
                      const SquareIcon(TpIcons.lock),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Text('Use the demo code to continue.', style: ts(14, w4, c.mutedGreen)),
            ),
            Container(height: 1, color: c.greenLine),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _boxes(),
                  const SizedBox(height: 22),
                  TpButton('Use demo code $demoOtp', onTap: () => setState(() => _otp.text = demoOtp)),
                  const SizedBox(height: 22),
                  Text('This is a prototype. No OTP is sent to a real number.', style: ts(12, w6, c.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
