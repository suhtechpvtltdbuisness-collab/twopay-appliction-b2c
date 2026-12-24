import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'ui.dart';

/// Groups a 10-digit Indian mobile number as "98765 43210".
class _MobileFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue next) {
    var digits = next.text.replaceAll(RegExp(r'\D'), '');
    // A pasted number may carry the country code.
    if (digits.length == 12 && digits.startsWith('91')) digits = digits.substring(2);
    if (digits.length > 10) digits = digits.substring(0, 10);
    final text = groupMobile(digits);
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

String groupMobile(String digits) =>
    digits.length > 5 ? '${digits.substring(0, 5)} ${digits.substring(5)}' : digits;

/// The 10 digits of a stored "+91 98765 43210" value.
String mobileDigits(String value) =>
    value.replaceFirst('+91', '').replaceAll(RegExp(r'\D'), '');

/// Example number for every mobile field.
const mobileHint = '98765 43210';

bool isValidMobile(String value) => mobileDigits(value).length == 10;

/// A design card whose value is typed directly in place.
class InputCard extends StatefulWidget {
  final String label;

  /// Example value shown while the field is empty.
  final String hint;
  final String initial;
  final ValueChanged<String> onChanged;
  final String note;
  final TpIcons? icon;
  final bool mobile;
  final TextInputType keyboard;
  final TextStyle labelStyle, valueStyle;
  final Color? border;
  final EdgeInsets padding;

  const InputCard({
    super.key,
    required this.label,
    this.hint = '',
    required this.initial,
    required this.onChanged,
    required this.labelStyle,
    required this.valueStyle,
    this.note = '',
    this.icon,
    this.mobile = false,
    this.keyboard = TextInputType.text,
    this.border,
    this.padding = const EdgeInsets.fromLTRB(13, 10, 13, 13),
  });

  @override
  State<InputCard> createState() => _InputCardState();
}

class _InputCardState extends State<InputCard> {
  late final _text = TextEditingController(
    text: widget.mobile ? groupMobile(mobileDigits(widget.initial)) : widget.initial,
  );
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  /// Selects the whole value on entry, so typing replaces the sample text.
  void _onFocus() {
    setState(() {});
    if (!_focus.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focus.hasFocus) {
        _text.selection = TextSelection(baseOffset: 0, extentOffset: _text.text.length);
      }
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: widget.labelStyle),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            if (widget.mobile) Text('+91 ', style: widget.valueStyle),
            Expanded(
              child: TextField(
                controller: _text,
                focusNode: _focus,
                style: widget.valueStyle,
                cursorColor: c.green,
                keyboardType: widget.mobile ? TextInputType.phone : widget.keyboard,
                inputFormatters: [if (widget.mobile) _MobileFormatter()],
                textCapitalization: widget.keyboard == TextInputType.name
                    ? TextCapitalization.words
                    : TextCapitalization.none,
                decoration: InputDecoration(
                  isCollapsed: true,
                  hintText: widget.hint.isEmpty && widget.mobile ? mobileHint : widget.hint,
                  hintStyle: placeholderStyle(widget.valueStyle, c),
                  hintMaxLines: 1,
                  border: InputBorder.none,
                  filled: false,
                  hoverColor: Colors.transparent,
                  focusColor: Colors.transparent,
                ),
                onTapOutside: (_) => _focus.unfocus(),
                onChanged: (v) => widget.onChanged(widget.mobile ? '+91 $v' : v.trim()),
              ),
            ),
          ],
        ),
        if (widget.note.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(widget.note, style: ts(12, w5, c.muted)),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      // Tapping anywhere on the card starts typing.
      // A plain box rather than an ink surface, so typing adds no grey tint.
      child: TextFieldTapRegion(
        child: MouseRegion(
          cursor: SystemMouseCursors.text,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _focus.requestFocus,
            child: Container(
              padding: widget.padding,
              decoration: BoxDecoration(
                color: c.card,
                border: Border.all(
                  color: _focus.hasFocus ? c.green : widget.border ?? c.line,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: widget.icon == null
                  ? body
                  : Row(
                      children: [
                        SquareIcon(widget.icon!, size: 36),
                        const SizedBox(width: 12),
                        Expanded(child: body),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
