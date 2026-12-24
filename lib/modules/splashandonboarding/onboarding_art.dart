import 'package:flutter/material.dart';
import '../../widgets/ui.dart';
import '../../utils/theme/palette.dart';

/// The three onboarding illustrations, drawn in Figma coordinates
/// (a 280 x 280 box around the circle).
class OnboardingArt extends StatelessWidget {
  final int page;
  const OnboardingArt(this.page, {super.key});

  @override
  Widget build(BuildContext context) => FittedBox(
    child: CustomPaint(size: const Size(280, 280), painter: _Art(page)),
  );
}

class _Art extends CustomPainter {
  final int page;
  const _Art(this.page);

  static const dark = Color(0xFF14301A);

  @override
  void paint(Canvas canvas, Size size) {
    // Figma origin of the artwork box.
    canvas.translate(-55, -134);
    Paint fill(Color c) => Paint()..color = c;
    void circle(double x, double y, double r, Color c) =>
        canvas.drawCircle(Offset(x, y), r, fill(c));
    void box(double l, double t, double w, double h, double r, Color c) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(l, t, w, h), Radius.circular(r)),
          fill(c),
        );
    void poly(List<Offset> points, Color c) =>
        canvas.drawPath(Path()..addPolygon(points, true), fill(c));
    void stroke(List<Offset> points, Color c, double width) => canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = c
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    circle(195, 274, 140, const Color(0xFFD9EFDB));
    circle(195, 274, 104, const Color(0xFFB5E0B7));

    switch (page) {
      case 0:
        poly(const [Offset(107, 250), Offset(284, 196), Offset(291, 210), Offset(219, 250), Offset(291, 290), Offset(284, 304)], Colors.white);
        poly(const [Offset(177, 176), Offset(197, 176), Offset(229, 234), Offset(197, 239)], Palette.orange);
        poly(const [Offset(197, 260), Offset(227, 265), Offset(197, 316), Offset(179, 316)], Palette.orange);
        box(101, 330, 110, 52, 14, Palette.orange);
        for (final (x, w) in [(113.0, 22.0), (141.0, 22.0), (169.0, 30.0)]) {
          box(x, 340, w, 17, 4, dark);
        }
        circle(129, 384, 10, Colors.white);
        circle(187, 384, 10, Colors.white);
        circle(281, 184, 6, Palette.orange);
        circle(97, 216, 4, Colors.white);
      case 1:
        box(141, 159, 108, 214, 22, Colors.white);
        box(151, 177, 88, 178, 12, dark);
        box(163, 197, 64, 13, 7, const Color(0xFF8A968D));
        box(163, 223, 64, 30, 15, Palette.orange);
        for (final (y, w) in [(269.0, 64.0), (289.0, 46.0), (309.0, 56.0)]) {
          box(163, y, w, 10, 5, const Color(0xFF506654));
        }
        circle(277, 206, 30, Palette.orange);
        poly(const [Offset(281, 189), Offset(265, 210), Offset(276, 210), Offset(272, 224), Offset(290, 201), Offset(278, 201)], dark);
        circle(113, 323, 28, Colors.white);
        canvas.drawPath(
          Path()
            ..moveTo(113, 305)
            ..cubicTo(105, 316, 99, 323, 99, 330)
            ..cubicTo(99, 349, 127, 349, 127, 330)
            ..cubicTo(127, 323, 121, 316, 113, 305),
          fill(dark),
        );
      default:
        Path shield(double top, double half, double side, double bottom) => Path()
          ..moveTo(195, top)
          ..lineTo(195 + half, top + side)
          ..lineTo(195 + half, 272)
          ..cubicTo(195 + half, 320, 228, 350, 195, bottom)
          ..cubicTo(162, 350, 195 - half, 320, 195 - half, 272)
          ..lineTo(195 - half, top + side)
          ..close();
        canvas.drawPath(shield(162, 82, 30, 380), fill(Colors.white));
        canvas.drawPath(shield(178, 68, 24, 366), fill(dark));
        box(153, 232, 84, 64, 12, Colors.white);
        canvas.drawRRect(
          RRect.fromRectAndCorners(const Rect.fromLTWH(153, 232, 84, 20), topLeft: const Radius.circular(12), topRight: const Radius.circular(12)),
          fill(Palette.orange),
        );
        circle(221, 274, 7, dark);
        circle(277, 336, 26, Palette.orange);
        stroke(const [Offset(265, 337), Offset(273, 345), Offset(290, 328)], dark, 6);
    }
  }

  @override
  bool shouldRepaint(_Art old) => old.page != page;
}
