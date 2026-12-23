import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../widgets/ui.dart';
import '../providers/auth_provider.dart';

class OtpArgs {
  final OtpRequest request;
  final String mobile, name;
  const OtpArgs({required this.request, required this.mobile, this.name = ''});
}

/// Two designed states: empty (white header) and code entered (navy header).
class OtpScreen extends ConsumerStatefulWidget {
  final OtpArgs args;
  const OtpScreen({super.key, required this.args});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  late final _otp = TextEditingController(text: widget.args.request.devOtp);
  late OtpRequest _request = widget.args.request;
  final _focus = FocusNode();
  bool _loading = false;
  Timer? _timer;
  int _wait = 0;

  @override
  void initState() {
    super.initState();
    _countDown();
  }

  /// The server refuses a resend until this has passed.
  void _countDown() {
    _wait = _request.resendAfter;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _wait <= 1) t.cancel();
      if (mounted) setState(() => _wait--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    setState(() => _loading = true);
    final ok = await attempt(context, () => ref.read(authProvider.notifier).verify(
      _request,
      widget.args.mobile,
      _otp.text,
      name: widget.args.name,
    ));
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
  }

  Future<void> _resend() async {
    await attempt(context, () async {
      final next = await ref.read(repositoryProvider).resendOtp(_request);
      if (!mounted) return;
      setState(() {
        _request = next;
        _otp.text = next.devOtp;
        _countDown();
      });
      showMessage(context, 'A new OTP has been sent');
    });
  }

  Widget _resendButton() => TextButton(
    onPressed: _wait > 0 ? null : _resend,
    child: Text(
      _wait > 0 ? 'Resend OTP in ${_wait}s' : 'Resend OTP',
      style: ts(13, w6, _wait > 0 ? context.c.muted : context.c.green),
    ),
  );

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
        subtitle: 'Code entered · ready to verify.',
        background: c.surface,
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        children: [
          _boxes(),
          const SizedBox(height: 22),
          TpButton('Verify and continue', arrow: true, loading: _loading, onTap: _verify),
          _resendButton(),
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
              child: Text('Enter the code sent to +91 ${widget.args.mobile}.', style: ts(14, w4, c.mutedGreen)),
            ),
            Container(height: 1, color: c.greenLine),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _boxes(),
                  const SizedBox(height: 22),
                  _resendButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
