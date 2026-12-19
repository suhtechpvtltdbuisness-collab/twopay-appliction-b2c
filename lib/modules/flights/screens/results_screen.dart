import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/ui.dart';
import '../providers/flights_provider.dart';

/// Outbound (leg 0) or return (leg 1) results.
class ResultsScreen extends ConsumerWidget {
  final int leg;
  const ResultsScreen({super.key, required this.leg});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final d = ref.watch(flightsProvider);
    final results = ref.watch(flightResultsProvider(leg));
    final from = leg == 0 ? d.from : d.to;
    final to = leg == 0 ? d.to : d.from;
    final date = shortDate(leg == 0 ? d.departOn : d.returnOn);

    return NavyPage(
      kicker: leg == 1 ? 'ROUND TRIP  /  RETURN' : d.roundTrip ? 'ROUND TRIP  /  OUTBOUND' : 'ONE WAY  /  FLIGHTS',
      title: leg == 0 ? 'Flight results' : 'Return flights',
      subtitle: '${from.code} → ${to.code}   ·   $date   ·   ${d.travellers.length} adults',
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 20),
      children: [
        ...results.when(
          loading: () => [const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))],
          error: (_, _) => [TpButton('Could not load flights. Retry', onTap: () => ref.invalidate(flightResultsProvider(leg)))],
          data: (flights) => [
            Text('${flights.length} nonstop flights  ·  Fare per adult, incl. GST', style: ts(12, w6, c.muted)),
            const SizedBox(height: 13),
            for (final (i, f) in flights.indexed)
              _FlightCard(
                f,
                // The demo wires only the first result.
                onSelect: i != 0 ? null : () {
                  ref.read(flightsProvider.notifier).chooseFlight(f, leg: leg);
                  Navigator.pushNamed(context, AppRoutes.seats, arguments: leg);
                },
              ),
            const SizedBox(height: 8),
            if (leg == 0)
              Text('Select the IndiGo result to try the seat-selection demo.', style: ts(11, w6, c.muted))
            else
              TpButton('View saved outbound seats', kind: ButtonKind.mint, onTap: () => Navigator.pushNamed(context, AppRoutes.savedSeats)),
          ],
        ),
      ],
    );
  }
}

class _FlightCard extends StatelessWidget {
  final Flight f;
  final VoidCallback? onSelect;
  const _FlightCard(this.f, {this.onSelect});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enabled = onSelect != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 13, 11),
      decoration: BoxDecoration(color: c.card, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${f.airline} · ${f.number}', style: ts(12, w7, c.teal)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text('${f.depart}  →  ${f.arrive}', style: ts(21, w7, c.ink))),
                    const SizedBox(height: 4),
                    Text('${f.duration}  ·  Nonstop  ·  Economy', style: ts(11.5, w6, c.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(rupees(f.fareWithGst), style: ts(19, w7, c.ink)),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Tap(
              onTap: onSelect,
              color: enabled ? c.navy : c.line.withValues(alpha: 0.5),
              radius: 10,
              padding: EdgeInsets.symmetric(horizontal: enabled ? 17 : 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(enabled ? 'Select flight' : 'Comparison fare', style: ts(14, w6, enabled ? Colors.white : c.muted)),
                  if (enabled) ...[const SizedBox(width: 9), const TpIcon(TpIcons.arrowRight, color: Colors.white, size: 13)],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
