import 'package:flutter/material.dart';
import '../../../utils/format.dart';
import '../../../widgets/ui.dart';
import '../../../core/models/seat.dart';

/// The cabin as the airline reports it: seats such as `12C`, six across.
class SeatMap extends StatelessWidget {
  final List<Seat> seats;
  final List<String> selected;

  /// The fare without a seat choice. Dearer seats are marked premium.
  final int baseFarePaise;
  final ValueChanged<Seat>? onTap;

  const SeatMap({super.key, required this.seats, required this.selected, required this.baseFarePaise, this.onTap});

  static final _number = RegExp(r'^(\d+)([A-Z])$');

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

    final byId = {for (final s in seats) s.number: s};
    final rows = <int>{};
    final letters = <String>{};
    for (final s in seats) {
      final match = _number.firstMatch(s.number);
      if (match == null) continue;
      rows.add(int.parse(match[1]!));
      letters.add(match[2]!);
    }
    final columns = letters.toList()..sort();
    final half = (columns.length + 1) ~/ 2;
    final left = columns.take(half), right = columns.skip(half);
    final premiums = {for (final s in seats) if (s.farePaise > baseFarePaise) s.farePaise - baseFarePaise}.toList()..sort();

    Widget seat(String id) {
      final data = byId[id];
      if (data == null) return const SizedBox(height: 38);
      final taken = !data.available;
      final chosen = selected.contains(id);
      final premium = data.farePaise > baseFarePaise;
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
          onTap: taken || onTap == null ? null : () => onTap!(data),
          child: Container(
            height: 31,
            margin: const EdgeInsets.only(bottom: 7),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: border),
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
          row([for (final l in left) letter(l)], const SizedBox(), [for (final l in right) letter(l)]),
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
                  for (final n in rows.toList()..sort())
                    row(
                      [for (final l in left) seat('$n$l')],
                      SizedBox(height: 38, child: Center(child: Text('$n', style: ts(11, w7, c.muted)))),
                      [for (final l in right) seat('$n$l')],
                    ),
                ],
              ),
            ],
          ),
          Text(
            premiums.isEmpty ? 'All seats at the quoted fare' : 'Premium seats from ${money(premiums.first)} extra',
            style: ts(10, w6, c.muted),
          ),
        ],
      ),
    );
  }
}
