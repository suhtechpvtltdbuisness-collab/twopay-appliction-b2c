import 'package:flutter/material.dart';
import '../../../utils/format.dart';
import '../../../widgets/ui.dart';
import '../providers/flights_provider.dart';

class LegCard extends StatelessWidget {
  final Leg leg;
  final bool isReturn;
  const LegCard(this.leg, {super.key, this.isReturn = false});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final f = leg.offer;
    final day = ist(f.departureAt);
    final date = '${shortDate(day)} ${day.year}'.toUpperCase();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.fromLTRB(13, 9, 13, 11),
      decoration: BoxDecoration(color: c.card, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${isReturn ? 'RETURN' : 'OUTBOUND'} · $date', style: ts(10, w7, c.teal)),
          const SizedBox(height: 7),
          Text('${f.from}  →  ${f.to}', style: ts(21, w7, c.ink)),
          const SizedBox(height: 4),
          Text('${f.airline} ${f.number} · ${clock(f.departureAt)}–${clock(f.arrivalAt)}', style: ts(12, w6, c.muted)),
          if (leg.seats.isNotEmpty) Text('Seats ${leg.seats.map((s) => s.number).join(', ')}', style: ts(12, w6, c.muted)),
        ],
      ),
    );
  }
}
