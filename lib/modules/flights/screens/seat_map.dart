import 'package:flutter/material.dart';
import '../../../data/models.dart';
import '../../../widgets/ui.dart';

/// 3-3 cabin, rows 8-14.
class SeatMap extends StatelessWidget {
  final Set<String> occupied;
  final List<String> selected;
  final String? suggested;
  final ValueChanged<String>? onTap;

  const SeatMap({super.key, required this.occupied, required this.selected, this.suggested, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final label = ts(9.5, w7, c.muted);

    Widget row(List<Widget> left, Widget aisle, List<Widget> right) => Row(
      children: [
        for (final w in left) Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: w)),
        SizedBox(width: 56, child: aisle),
        for (final w in right) Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: w)),
      ],
    );
    Widget letter(String l) => Center(child: Text(l, style: ts(11, w7, c.muted)));

    Widget seat(String id) {
      final taken = occupied.contains(id);
      final chosen = selected.contains(id);
      final premium = isPremiumSeat(id);
      final hint = id == suggested;
      final (bg, border, fg) = chosen
          ? (const Color(0xFF17644F), const Color(0xFF17644F), Colors.white)
          : taken
          ? (c.line.withValues(alpha: 0.55), c.line, c.muted)
          : premium
          ? (Palette.premium, Palette.premiumLine, const Color(0xFF102641))
          : (c.card, const Color(0xFF9DBFB4), c.ink);
      return Semantics(
        button: !taken && onTap != null,
        selected: chosen,
        label: 'Seat $id${taken ? ' occupied' : premium ? ' premium' : ''}',
        excludeSemantics: true,
        child: GestureDetector(
          key: ValueKey('seat-$id'),
          onTap: taken || onTap == null ? null : () => onTap!(id),
          child: Container(
            height: 31,
            margin: const EdgeInsets.only(bottom: 7),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: hint ? c.teal : border, width: hint ? 2 : 1),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(taken ? '×' : id, style: ts(11, w7, fg, height: 1.2)),
                const SizedBox(height: 3),
                Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  color: chosen ? Colors.white54 : premium && !taken ? Palette.premiumLine : border,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 7),
      decoration: BoxDecoration(color: c.card, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(22)),
      child: Column(
        children: [
          Container(
            width: 174,
            height: 25,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.mint, borderRadius: BorderRadius.circular(13)),
            child: Text('FRONT OF CABIN', style: ts(9.5, w7, c.teal)),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Text('WINDOW', style: label),
              Expanded(child: Center(child: Text('AISLE', style: label))),
              Text('WINDOW', style: label),
            ],
          ),
          const SizedBox(height: 6),
          row([letter('A'), letter('B'), letter('C')], const SizedBox(), [letter('D'), letter('E'), letter('F')]),
          const SizedBox(height: 6),
          Stack(
            children: [
              Positioned.fill(
                bottom: 2,
                child: Center(
                  child: Container(width: 40, decoration: BoxDecoration(color: c.navyBg, borderRadius: BorderRadius.circular(10))),
                ),
              ),
              Column(
                children: [
                  for (var n = 8; n <= 14; n++)
                    row(
                      [seat('${n}A'), seat('${n}B'), seat('${n}C')],
                      SizedBox(height: 38, child: Center(child: Text('$n', style: ts(11, w7, c.muted)))),
                      [seat('${n}D'), seat('${n}E'), seat('${n}F')],
                    ),
                ],
              ),
            ],
          ),
          Text('Premium ₹650 each  ·  Standard seats included', style: ts(10, w6, c.muted)),
        ],
      ),
    );
  }
}
