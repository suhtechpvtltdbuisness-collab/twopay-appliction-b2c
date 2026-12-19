import 'package:flutter/material.dart';

/// The line icons used in the Figma screens, drawn on a 24x24 grid.
enum TpIcons {
  home, send, wallet, clock, user, bus, phone, zap, drop, flame, wifi, lock,
  check, card, bank, mail, ticket, help, chevronRight, arrowRight, back, swap,
}

class TpIcon extends StatelessWidget {
  final TpIcons icon;
  final Color color;
  final double size;
  const TpIcon(this.icon, {super.key, required this.color, this.size = 20});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _IconPainter(icon, color),
  );
}

class _IconPainter extends CustomPainter {
  final TpIcons icon;
  final Color color;
  const _IconPainter(this.icon, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final s = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void line(double a, double b, double c, double d) =>
        canvas.drawLine(Offset(a, b), Offset(c, d), s);
    void poly(List<double> v, {bool close = false}) {
      final path = Path()..moveTo(v[0], v[1]);
      for (var i = 2; i < v.length; i += 2) {
        path.lineTo(v[i], v[i + 1]);
      }
      if (close) path.close();
      canvas.drawPath(path, s);
    }

    void circle(double x, double y, double r) =>
        canvas.drawCircle(Offset(x, y), r, s);
    void box(double l, double t, double w, double h, double r) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(l, t, w, h), Radius.circular(r)),
          s,
        );

    switch (icon) {
      case TpIcons.home:
        poly([3, 10, 12, 3, 21, 10, 21, 21, 3, 21], close: true);
        poly([9, 21, 9, 13, 15, 13, 15, 21]);
      case TpIcons.send:
        poly([21, 3, 14.5, 21, 11, 13, 3, 9.5], close: true);
        line(21, 3, 11, 13);
      case TpIcons.wallet:
        box(3, 4, 18, 16, 3);
        line(3, 9, 21, 9);
        box(14, 12.5, 7, 4, 1.5);
      case TpIcons.clock:
        circle(12, 12, 9);
        poly([12, 7, 12, 12, 15.5, 14]);
      case TpIcons.user:
        circle(12, 8, 4);
        canvas.drawPath(
          Path()
            ..moveTo(4.5, 21)
            ..cubicTo(4.5, 13.5, 19.5, 13.5, 19.5, 21),
          s,
        );
      case TpIcons.bus:
        box(5, 3, 14, 15, 2.5);
        line(5, 11, 19, 11);
        line(8, 18, 8, 21);
        line(16, 18, 16, 21);
        line(8.5, 14.5, 8.6, 14.5);
        line(15.5, 14.5, 15.6, 14.5);
      case TpIcons.phone:
        box(6, 2.5, 12, 19, 2.5);
        line(11.5, 18, 12.5, 18);
      case TpIcons.zap:
        poly([13, 2, 4, 14, 11, 14, 10, 22, 20, 10, 13, 10], close: true);
      case TpIcons.drop:
        canvas.drawPath(
          Path()
            ..moveTo(12, 3)
            ..cubicTo(9, 7, 6, 10.5, 6, 14.5)
            ..cubicTo(6, 23, 18, 23, 18, 14.5)
            ..cubicTo(18, 10.5, 15, 7, 12, 3),
          s,
        );
      case TpIcons.flame:
        canvas.drawPath(
          Path()
            ..moveTo(12, 3)
            ..cubicTo(13, 7, 18, 9, 18, 14.5)
            ..cubicTo(18, 23, 6, 23, 6, 14.5)
            ..cubicTo(6, 11, 8, 9, 9, 8)
            ..cubicTo(9, 11, 10, 12, 11, 12)
            ..cubicTo(13, 11, 13, 7, 12, 3),
          s,
        );
      case TpIcons.wifi:
        for (final r in [13.0, 8.5, 4.0]) {
          canvas.drawArc(
            Rect.fromCircle(center: const Offset(12, 19), radius: r),
            -2.36,
            1.57,
            false,
            s,
          );
        }
        line(12, 19, 12.1, 19);
      case TpIcons.lock:
        box(5, 11, 14, 10, 2);
        canvas.drawPath(
          Path()
            ..moveTo(8, 11)
            ..lineTo(8, 7)
            ..cubicTo(8, 1.8, 16, 1.8, 16, 7)
            ..lineTo(16, 11),
          s,
        );
        line(12, 15, 12, 17);
      case TpIcons.check:
        poly([4, 12.5, 9.5, 18, 20, 7]);
      case TpIcons.card:
        box(3, 5, 18, 14, 2.5);
        line(3, 10, 21, 10);
        line(6, 15, 10, 15);
      case TpIcons.bank:
        poly([3, 9, 12, 3.5, 21, 9], close: true);
        for (final x in [6.0, 10.0, 14.0, 18.0]) {
          line(x, 12, x, 17);
        }
        line(3, 21, 21, 21);
      case TpIcons.mail:
        box(3, 5, 18, 14, 2);
        poly([3.5, 7, 12, 13, 20.5, 7]);
      case TpIcons.ticket:
        poly([5, 3, 19, 3, 19, 21, 16, 19, 12, 21, 8, 19, 5, 21], close: true);
        line(9, 8, 15, 8);
        line(9, 12, 15, 12);
      case TpIcons.help:
        circle(12, 12, 9);
        canvas.drawPath(
          Path()
            ..moveTo(9.3, 9.3)
            ..cubicTo(10, 5.8, 15.5, 6.6, 14.7, 10)
            ..cubicTo(14.3, 11.5, 12, 11.7, 12, 13.5),
          s,
        );
        line(12, 17, 12.1, 17);
      case TpIcons.chevronRight:
        poly([9, 6, 15, 12, 9, 18]);
      case TpIcons.arrowRight:
        line(4, 12, 20, 12);
        poly([13, 5, 20, 12, 13, 19]);
      case TpIcons.swap:
        line(3, 8, 20, 8);
        poly([15, 3, 20, 8, 15, 13]);
        line(4, 16, 21, 16);
        poly([9, 11, 4, 16, 9, 21]);
      case TpIcons.back:
        poly([15, 5, 8, 12, 15, 19]);
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon || old.color != color;
}
