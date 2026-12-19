import 'package:flutter/material.dart';
import '../../../data/models.dart';
import '../../../utils/format.dart';
import '../../../widgets/ui.dart';

class LegCard extends StatelessWidget {
  final Leg leg;
  final bool isReturn;
  const LegCard(this.leg, {super.key, this.isReturn = false});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final date = '${shortDate(leg.date)} ${leg.date.year}'.toUpperCase();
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
          Text('${leg.from.code}  →  ${leg.to.code}', style: ts(21, w7, c.ink)),
          const SizedBox(height: 4),
          Text('${leg.flight.airline} ${leg.flight.number} · ${leg.flight.depart}–${leg.flight.arrive}', style: ts(12, w6, c.muted)),
        ],
      ),
    );
  }
}
