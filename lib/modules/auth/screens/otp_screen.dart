import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../widgets/ui.dart';
import '../../../core/responses/otp_response.dart';
import '../providers/otp_provider.dart';

class OtpArgs {
  final OtpResponse request;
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
  final _focus = FocusNode();

  @override
  void dispose() {
    _otp.dispose();
    _focus.dispose();
    super.dispose();
  }

  Widget _resendButton() {
    final wait = ref.watch(otpProvider(widget.args)).wait;
    return TextButton(
      onPressed: wait > 0 ? null : ref.read(otpProvider(widget.args).notifier).resend,
      child: Text(
        wait > 0 ? 'Resend OTP in ${wait}s' : 'Resend OTP',
        style: ts(13, w6, wait > 0 ? context.c.muted : context.c.green),
      ),
    );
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
    final loading = ref.watch(otpProvider(widget.args).select((s) => s.loading));
    // A resent code replaces what was typed.
    ref.listen(otpProvider(widget.args).select((s) => s.request), (_, next) => _otp.text = next.devOtp);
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
          TpButton(
            'Verify and continue',
            arrow: true,
            loading: loading,
            onTap: () => ref.read(otpProvider(widget.args).notifier).verify(_otp.text),
          ),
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
