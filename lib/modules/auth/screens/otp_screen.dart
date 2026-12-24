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

  /// Keeps the same text field, and so the keyboard, when the page switches
  /// between its two designs.
  final _boxesKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _otp.addListener(_onCode);
    _focus.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  /// The caret is hidden, so typing always continues after the last digit.
  void _onCode() {
    final end = TextSelection.collapsed(offset: _otp.text.length);
    if (_otp.selection != end) {
      _otp.selection = end; // calls this listener again
      return;
    }
    _refresh();
  }

  @override
  void dispose() {
    _otp.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final accepted = await ref.read(otpProvider(widget.args).notifier).verify(_otp.text);
    if (accepted || !mounted) return;
    _otp.clear();
    _focus.requestFocus();
  }

  Widget _resendButton() {
    final c = context.c;
    final state = ref.watch(otpProvider(widget.args));
    final enabled = state.wait == 0 && !state.busy;
    return Column(
      children: [
        if (state.resent)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TpIcon(TpIcons.check, color: c.green, size: 16),
                const SizedBox(width: 6),
                Flexible(child: Text('New OTP sent to +91 ${widget.args.mobile}', style: ts(13, w6, c.green))),
              ],
            ),
          ),
        TextButton(
          onPressed: enabled ? ref.read(otpProvider(widget.args).notifier).resend : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.resending) ...[
                SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: c.green)),
                const SizedBox(width: 10),
              ],
              Text(
                state.resending
                    ? 'Sending OTP…'
                    : state.wait > 0
                    ? 'Resend OTP in ${state.wait}s'
                    : 'Resend OTP',
                style: ts(13, w6, enabled || state.resending ? c.green : c.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _boxes() {
    final c = context.c;
    final code = _otp.text;
    return Container(
      key: _boxesKey,
      padding: const EdgeInsets.fromLTRB(15, 11, 15, 17),
      decoration: BoxDecoration(color: c.mint, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('6-DIGIT VERIFICATION CODE', style: ts(10, w7, c.teal)),
          const SizedBox(height: 15),
          Stack(
            children: [
              Row(
                children: [
                  for (var i = 0; i < 6; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        height: 45,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.card,
                          // Marks the box the next digit goes into.
                          border: Border.all(color: _focus.hasFocus && i == code.length ? c.green : c.line),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          i < code.length ? code[i] : '–',
                          style: i < code.length ? ts(16, w7, c.ink) : placeholderStyle(ts(16, w7, c.ink), c),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              // Invisible field over the boxes. It takes the taps itself, so
              // tapping reopens a keyboard that was closed half way.
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  alwaysIncludeSemantics: true,
                  child: TextField(
                    controller: _otp,
                    focusNode: _focus,
                    autofocus: true,
                    // The only field here, so a stray click must not stop typing.
                    onTapOutside: (_) {},
                    showCursor: false,
                    enableInteractiveSelection: false,
                    selectAllOnFocus: false,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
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
    final loading = ref.watch(otpProvider(widget.args).select((s) => s.verifying));
    // A resent code replaces what was typed.
    ref.listen(otpProvider(widget.args).select((s) => s.request), (_, next) {
      _otp.text = next.devOtp;
      _focus.requestFocus();
    });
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
            onTap: _verify,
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
