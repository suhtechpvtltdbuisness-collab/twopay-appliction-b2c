import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/demo_data.dart';
import '../../../data/models.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/ui.dart';
import '../providers/flights_provider.dart';

class FlightSearchScreen extends ConsumerWidget {
  const FlightSearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final d = ref.watch(flightsProvider);
    final flights = ref.read(flightsProvider.notifier);
    void open(String route, [Object? args]) => Navigator.pushNamed(context, route, arguments: args);

    Widget field(String label, String value, {VoidCallback? onTap, bool disabled = false}) => Tap(
      onTap: onTap,
      color: disabled ? c.line.withValues(alpha: 0.35) : c.card,
      border: c.line,
      padding: const EdgeInsets.fromLTRB(13, 10, 12, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: ts(11, w6, c.muted)),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(value, style: ts(15, w7, disabled ? c.muted : c.ink)),
                ),
              ],
            ),
          ),
          if (!disabled) Text('›', style: ts(20, w7, c.teal)),
        ],
      ),
    );

    Widget segment(String label, bool round) => Expanded(
      child: Semantics(
        selected: d.roundTrip == round,
        child: Tap(
          onTap: () => flights.setRoundTrip(round),
          color: d.roundTrip == round ? c.navy : Colors.transparent,
          radius: 11,
          child: SizedBox(
            height: 40,
            child: Center(child: Text(label, style: ts(14, w7, d.roundTrip == round ? Colors.white : c.muted))),
          ),
        ),
      ),
    );

    return NavyPage(
      kicker: 'FLIGHTS',
      title: 'Search flights',
      subtitle: 'Book domestic flights and choose your seats.',
      padding: const EdgeInsets.fromLTRB(24, 21, 24, 20),
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: c.line.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(14)),
          child: Row(children: [segment('One way', false), segment('Round trip', true)]),
        ),
        const SizedBox(height: 15),
        Stack(
          children: [
            Column(
              children: [
                field('From city', '${d.from.city} (${d.from.code})', onTap: () => open(AppRoutes.airports, true)),
                const SizedBox(height: 12),
                field('To city', '${d.to.city} (${d.to.code})', onTap: () => open(AppRoutes.airports, false)),
              ],
            ),
            Positioned(
              right: 44,
              top: 0,
              bottom: 0,
              child: Center(
                child: Semantics(
                  button: true,
                  label: 'Swap cities',
                  child: Tap(
                    onTap: flights.swap,
                    color: Palette.premium,
                    radius: 12,
                    child: const SizedBox.square(
                      dimension: 40,
                      child: Center(child: Text('↑↓', style: TextStyle(color: Color(0xFF102641), fontSize: 15, fontWeight: w7))),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: field('Departure', longDate(d.departOn), onTap: () => open(AppRoutes.dates))),
            const SizedBox(width: 12),
            Expanded(
              child: d.roundTrip
                  ? field('Return', longDate(d.returnOn), onTap: () => open(AppRoutes.dates))
                  : field('Return', 'Round trip only', disabled: true),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: field('Passengers', '${d.travellers.length} adults', onTap: () => open(AppRoutes.travellers))),
            const SizedBox(width: 12),
            Expanded(child: field('Travel class', 'Economy', onTap: () => open(AppRoutes.travellers))),
          ],
        ),
        const SizedBox(height: 19),
        if (d.isDemoRoute) ...[
          TpButton('Search flights', arrow: true, onTap: () => open(AppRoutes.results, 0)),
          const SizedBox(height: 12),
          Text('Demo fares · 2 adults · Economy cabin', style: ts(12, w6, c.muted)),
          const Spacer(),
          const SizedBox(height: 24),
          TpButton('View bookings', kind: ButtonKind.mint, onTap: () => open(AppRoutes.bookings)),
          const SizedBox(height: 4),
        ] else ...[
          TpButton('Restore demo route', onTap: flights.restoreRoute),
          const SizedBox(height: 12),
          Text('The wired demo starts in Hyderabad.', style: ts(12, w6, c.muted)),
        ],
      ],
    );
  }
}

/// A list of choices followed by "Back to search".
class _PickerPage extends StatelessWidget {
  final String kicker, title, subtitle;
  final List<Widget> cards;
  const _PickerPage(this.kicker, this.title, this.subtitle, this.cards);

  @override
  Widget build(BuildContext context) => NavyPage(
    kicker: kicker,
    title: title,
    subtitle: subtitle,
    padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
    children: [
      ...cards,
      const SizedBox(height: 16),
      TpButton('Back to search', onTap: () => goBack(context)),
    ],
  );
}

class _Choice extends StatelessWidget {
  final String label, value;
  final double size;
  final VoidCallback? onTap;
  const _Choice(this.label, this.value, {this.onTap, this.size = 15});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Tap(
      onTap: onTap,
      color: context.c.card,
      border: context.c.line,
      padding: const EdgeInsets.fromLTRB(13, 9, 13, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: ts(11, w6, context.c.muted)),
          const SizedBox(height: 6),
          Text(value, style: ts(size, w7, context.c.ink)),
        ],
      ),
    ),
  );
}

class AirportsScreen extends ConsumerWidget {
  final bool isFrom;
  const AirportsScreen({super.key, required this.isFrom});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void choose(Airport a) {
      ref.read(flightsProvider.notifier).setAirport(a, isFrom: isFrom);
      goBack(context);
    }

    return _PickerPage('CITY PICKER', 'Airport suggestions', 'Example search: Hyderabad or New Delhi', [
      for (final a in airports)
        _Choice('${a.code} · ${a.city}', a.name, size: a == mumbai ? 12 : 15, onTap: () => choose(a)),
    ]);
  }
}

class DatesScreen extends ConsumerWidget {
  const DatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flights = ref.read(flightsProvider.notifier);
    void done(void Function() change) {
      change();
      goBack(context);
    }

    return _PickerPage('DATE PICKER', 'Travel dates', 'December 2026 · Demo itinerary', [
      _Choice(shortDate(departureDate), 'Departure · Hyderabad → New Delhi', onTap: () => done(() => flights.setDeparture(departureDate))),
      _Choice(shortDate(DateTime(2026, 12, 21)), 'Earliest eligible return date', onTap: () => done(() => flights.setReturn(DateTime(2026, 12, 21)))),
      _Choice(shortDate(returnDate), 'Return · New Delhi → Hyderabad', onTap: () => done(() => flights.setReturn(returnDate))),
    ]);
  }
}

class TravellersScreen extends ConsumerWidget {
  const TravellersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = ref.watch(flightsProvider).travellers.map((p) => p.name).join(' and ');
    return _PickerPage('TRAVELLERS', 'Travellers and class', 'This demo itinerary uses two adult passengers.', [
      _Choice('2 adults', names),
      const _Choice('Economy', 'Standard cabin · 3–3 Airbus A320 layout'),
    ]);
  }
}
