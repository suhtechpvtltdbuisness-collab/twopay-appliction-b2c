import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../roots/routes.dart';
import '../utils/theme/app_theme.dart';
import '../utils/theme/palette.dart';
import 'tp_icons.dart';

export '../utils/theme/app_theme.dart';
export '../utils/theme/palette.dart';
export 'tp_icons.dart';

/// Goes back, or home when there is nothing to go back to.
void goBack(BuildContext context) {
  if (Navigator.canPop(context)) {
    Navigator.pop(context);
  } else {
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }
}

/// Screen with the navy Figma header and a pale body.
class NavyPage extends StatelessWidget {
  final String kicker;
  final String title;
  final String subtitle;
  final bool back;
  final double titleSize;
  final Widget? headerFooter;
  final Color? background;
  final EdgeInsets padding;
  final List<Widget> children;

  const NavyPage({
    super.key,
    required this.kicker,
    required this.title,
    this.subtitle = '',
    this.back = true,
    this.titleSize = 29,
    this.headerFooter,
    this.background,
    this.padding = const EdgeInsets.fromLTRB(24, 24, 24, 24),
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final top = MediaQuery.paddingOf(context).top;
    final kickerText = Text(kicker, style: ts(11, w7, c.kicker));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: background ?? c.navyBg,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: c.navy,
              padding: EdgeInsets.fromLTRB(24, top, 24, headerFooter == null ? 18 : 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (back)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Row(
                        children: [
                          Semantics(
                            key: const ValueKey('back'),
                            button: true,
                            label: 'Back',
                            child: Material(
                              color: c.backOnNavy,
                              borderRadius: BorderRadius.circular(11),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(11),
                                onTap: () => goBack(context),
                                child: const SizedBox(
                                  width: 36,
                                  height: 32,
                                  child: Center(
                                    child: TpIcon(
                                      TpIcons.back,
                                      color: Colors.white,
                                      size: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(child: kickerText),
                        ],
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: kickerText,
                    ),
                  SizedBox(height: !back ? 17 : headerFooter == null ? 12 : 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title,
                        maxLines: 1,
                        style: ts(titleSize, w7, Colors.white, height: 1.25, spacing: -0.3),
                      ),
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Text(subtitle, style: ts(12.5, w5, c.onNavySub)),
                  ],
                  ?headerFooter,
                ],
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: FillScroll(padding: padding, children: children),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Scrolls when content is tall; lets [Spacer] work when it is short.
class FillScroll extends StatelessWidget {
  final EdgeInsets padding;
  final List<Widget> children;
  const FillScroll({super.key, required this.padding, required this.children});

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: padding,
        sliver: SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ],
  );
}

/// White-header screen (the green half of the Figma).
class GreenPage extends StatelessWidget {
  final String kicker;
  final String title;
  final String subtitle;
  final TpIcons trailing;
  final bool back;
  final double progress;
  final double subtitleGap, headerBottom;
  final List<Widget> children;

  const GreenPage({
    super.key,
    required this.kicker,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.back = true,
    this.progress = 0,
    this.subtitleGap = 4,
    this.headerBottom = 17,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: back ? 48 : 12,
                    child: back
                        ? Row(
                            children: [
                              const PaleBackButton(),
                              const SizedBox(width: 17),
                              Text(
                                kicker,
                                style: ts(10, w7, c.green, spacing: 1.6),
                              ),
                            ],
                          )
                        : null,
                  ),
                  if (!back) Text(kicker, style: ts(10, w7, c.green, spacing: 1.6)),
                  SizedBox(height: back ? 6 : 10),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                title,
                                maxLines: 1,
                                style: ts(30, w7, c.inkGreen, height: 1.25),
                              ),
                            ),
                            SizedBox(height: subtitleGap),
                            Text(subtitle, style: ts(14, w4, c.mutedGreen)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      SquareIcon(trailing),
                    ],
                  ),
                  SizedBox(height: headerBottom),
                ],
              ),
            ),
            Stack(
              children: [
                Container(height: 1, color: c.greenLine),
                if (progress > 0)
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(height: 4, color: c.inkGreen),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PaleBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  const PaleBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    key: const ValueKey('back'),
    button: true,
    label: 'Back',
    child: Tap(
      onTap: onTap ?? () => goBack(context),
      color: context.c.greenSoft,
      radius: 11,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: TpIcon(TpIcons.back, color: context.c.inkGreen, size: 18),
        ),
      ),
    ),
  );
}

/// Icon on a pale rounded square.
class SquareIcon extends StatelessWidget {
  final TpIcons icon;
  final double size;
  final Color? background;
  const SquareIcon(this.icon, {super.key, this.size = 40, this.background});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background ?? context.c.greenSoft,
      borderRadius: BorderRadius.circular(size * 0.28),
    ),
    child: Center(child: TpIcon(icon, color: context.c.green, size: size * 0.5)),
  );
}

/// Rounded tappable surface with optional border.
class Tap extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color? border;
  final double radius;
  final EdgeInsetsGeometry padding;

  const Tap({
    super.key,
    required this.child,
    this.onTap,
    required this.color,
    this.border,
    this.radius = 14,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: border == null ? BorderSide.none : BorderSide(color: border!),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

enum ButtonKind { navy, mint, green, red }

class TpButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final ButtonKind kind;
  final bool arrow;
  final bool loading;

  const TpButton(
    this.label, {
    super.key,
    required this.onTap,
    this.kind = ButtonKind.navy,
    this.arrow = false,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final disabled = onTap == null && !loading;
    final (bg, fg, height) = switch (kind) {
      ButtonKind.navy => (c.navy, Colors.white, 50.0),
      ButtonKind.mint => (c.mint, c.teal, 45.0),
      ButtonKind.green => (c.green, Colors.white, 52.0),
      ButtonKind.red => (AppColors.darkRed, Colors.white, 48.0),
    };
    final color = disabled ? c.line.withValues(alpha: 0.7) : bg;
    final text = disabled ? c.muted : fg;
    return Semantics(
      button: true,
      enabled: !disabled,
      child: Tap(
        onTap: loading ? null : onTap,
        color: color,
        radius: kind == ButtonKind.green ? 14 : 12,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Center(
            child: loading
                ? SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(label, style: ts(14, kind == ButtonKind.green ? w6 : w5, text)),
                        ),
                        if (arrow) ...[
                          const SizedBox(width: 10),
                          TpIcon(TpIcons.arrowRight, color: text, size: 14),
                        ],
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// An empty field's text: the value's own size, lighter so it does not read as filled in.
TextStyle placeholderStyle(TextStyle value, Palette c) =>
    // Built with ts, since each Inter weight is its own font family.
    ts(value.fontSize!, w4, c.muted.withValues(alpha: 0.75), height: value.height);

/// Label / value / note card used across the navy screens.
class InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final String note;
  final bool tinted;

  /// True while [value] is only a prompt such as "Select gender".
  final bool placeholder;
  final double valueSize;
  final VoidCallback? onTap;

  const InfoCard({
    super.key,
    required this.label,
    required this.value,
    this.note = '',
    this.tinted = false,
    this.placeholder = false,
    this.valueSize = 16,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final valueStyle = ts(valueSize, w7, c.ink, height: 1.35);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Tap(
        onTap: onTap,
        color: tinted ? c.mint : c.card,
        border: c.line,
        padding: const EdgeInsets.fromLTRB(13, 10, 13, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: ts(10, w7, c.teal)),
            const SizedBox(height: 4),
            Text(value, style: placeholder ? placeholderStyle(valueStyle, c) : valueStyle),
            if (note.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(note, style: ts(12, w5, c.muted)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Bordered row with icon, title, subtitle and chevron (white screens).
class RowCard extends StatelessWidget {
  final TpIcons? icon;
  final String title;
  final String? subtitle;
  final Color? subtitleColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final double vertical;
  final bool selected;

  const RowCard({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.subtitleColor,
    this.trailing,
    this.onTap,
    this.vertical = 16,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Tap(
        onTap: onTap,
        color: selected ? c.greenSoft : c.card,
        border: selected ? c.green : c.greenLine,
        padding: EdgeInsets.symmetric(
          horizontal: icon == null ? 16 : 11,
          vertical: icon == null ? vertical : vertical - 2,
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              SquareIcon(icon!, size: 36),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: ts(15, w6, c.inkGreen)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: ts(12, w4, subtitleColor ?? c.mutedGreen),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                TpIcon(TpIcons.chevronRight, color: c.mutedGreen, size: 18),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final double size;
  const SectionTitle(this.text, {super.key, this.size = 16});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: ts(size, w7, context.c.inkGreen)),
  );
}

/// A section title with a text action at the right edge, on one line.
class SectionHeader extends StatelessWidget {
  final String text, action;
  final VoidCallback onTap;
  final double size;
  const SectionHeader(this.text, {super.key, required this.action, required this.onTap, this.size = 16});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(text, style: ts(size, w7, c.inkGreen))),
          TextButton(
            onPressed: onTap,
            // No side padding, so the label lines up with the cards below.
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(48, 36),
              alignment: Alignment.centerRight,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              overlayColor: Colors.transparent,
            ),
            child: Text(action, style: ts(12, w6, c.green)),
          ),
        ],
      ),
    );
  }
}

/// White bottom sheet with a title, close button and a list of choices.
Future<String?> pickOption(
  BuildContext context,
  String title,
  List<String> options,
) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  backgroundColor: context.c.surface,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: (context) {
    final c = context.c;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height - 52,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 25, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: ts(20, w7, c.inkGreen))),
                Tap(
                  onTap: () => Navigator.pop(context),
                  color: c.greenSoft,
                  radius: 12,
                  child: SizedBox.square(
                    dimension: 40,
                    child: Center(
                      child: Text('×', style: ts(22, w6, c.inkGreen)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final o in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Tap(
                  onTap: () => Navigator.pop(context, o),
                  color: c.card,
                  border: c.greenLine,
                  radius: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(o, style: ts(14, w6, c.inkGreen))),
                      TpIcon(TpIcons.chevronRight, color: c.green, size: 16),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  },
);

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// The widgets for a loading, failed or loaded request.
List<Widget> asyncList<T>(
  AsyncValue<T> value, {
  required VoidCallback onRetry,
  required List<Widget> Function(T data) data,
}) => value.when(
  skipLoadingOnRefresh: false,
  loading: () => const [Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))],
  error: (e, _) => [
    InfoCard(label: 'COULD NOT LOAD', value: '$e', note: 'Check your connection and try again.'),
    TpButton('Retry', onTap: onRetry),
  ],
  data: data,
);

/// A date picker limited to the given range.
Future<DateTime?> pickDate(BuildContext context, {required DateTime initial, required DateTime first, required DateTime last}) =>
    showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? first : initial.isAfter(last) ? last : initial,
      firstDate: first,
      lastDate: last,
    );
