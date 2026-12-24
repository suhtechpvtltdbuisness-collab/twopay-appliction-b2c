import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/ui.dart';
import '../providers/flights_provider.dart';
import '../models/flight_offer.dart';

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
      subtitle: '${from.code} → ${to.code}   ·   $date   ·   ${d.headLabel}',
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 20),
      children: [
        ...asyncList(
          results,
          onRetry: () => ref.invalidate(flightResultsProvider(leg)),
          data: (flights) => [
            if (flights.isEmpty)
              const InfoCard(label: 'NO FLIGHTS', value: 'Nothing found for this date', note: 'Try another date or route.')
            else
              Text('${flights.length} flights  ·  Fare per adult', style: ts(12, w6, c.muted)),
            const SizedBox(height: 13),
            for (final f in flights)
              _FlightCard(
                f,
                onSelect: () {
                  ref.read(flightsProvider.notifier).chooseFlight(f, leg: leg);
                  Navigator.pushNamed(context, AppRoutes.seats, arguments: leg);
                },
              ),
            const SizedBox(height: 8),
            if (leg == 1)
              TpButton('View saved outbound seats', kind: ButtonKind.mint, onTap: () => Navigator.pushNamed(context, AppRoutes.savedSeats)),
          ],
        ),
      ],
    );
  }
}

class _FlightCard extends StatelessWidget {
  final FlightOffer f;
  final VoidCallback onSelect;
  const _FlightCard(this.f, {required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 13, 11),
      decoration: BoxDecoration(color: c.card, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${f.airline} · ${f.number}${f.refundable ? ' · Refundable' : ''}', style: ts(12, w7, c.teal)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text('${clock(f.departureAt)}  →  ${clock(f.arrivalAt)}', style: ts(21, w7, c.ink))),
                    const SizedBox(height: 4),
                    Text('${span(f.departureAt, f.arrivalAt)}  ·  ${f.baggage}', style: ts(11.5, w6, c.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(money(f.farePaise), style: ts(19, w7, c.ink)),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Tap(
              onTap: onSelect,
              color: c.navy,
              radius: 10,
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Select flight', style: ts(14, w6, Colors.white)),
                  const SizedBox(width: 9),
                  const TpIcon(TpIcons.arrowRight, color: Colors.white, size: 13),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
