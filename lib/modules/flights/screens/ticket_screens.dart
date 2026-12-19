import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/ui.dart';
import 'leg_card.dart';

class ConfirmedScreen extends StatelessWidget {
  final Booking booking;
  const ConfirmedScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return NavyPage(
      back: false,
      kicker: 'BOOKING  /  CONFIRMED',
      title: 'You’re ready to fly',
      subtitle: 'Your demo booking is confirmed for ${booking.passengers.length} adults.',
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 24),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(17, 15, 17, 14),
          decoration: BoxDecoration(color: c.mint, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('✓  BOOKING CONFIRMED', style: ts(12, w7, c.teal)),
              const SizedBox(height: 13),
              Text(booking.reference, style: ts(36, w7, c.ink)),
              const SizedBox(height: 7),
              Text('TwoPay booking reference · Demo', style: ts(11.5, w6, c.muted)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        for (final (i, leg) in booking.legs.indexed) LegCard(leg, isReturn: i == 1),
        const SizedBox(height: 21),
        TpButton('View e-ticket', arrow: true, onTap: () => Navigator.pushNamed(context, AppRoutes.ticket, arguments: booking)),
        const SizedBox(height: 12),
        TpButton('View bookings', kind: ButtonKind.mint, onTap: () => Navigator.pushNamed(context, AppRoutes.bookings)),
      ],
    );
  }
}

class TicketScreen extends StatelessWidget {
  final Booking booking;
  const TicketScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return NavyPage(
      kicker: 'TWOPAY  /  E-TICKET',
      title: 'Flight e-ticket',
      subtitle: 'Demo itinerary · Not valid for travel.',
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 20),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(15, 14, 15, 20),
          decoration: BoxDecoration(color: c.card, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(18)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('BOOKING REFERENCE', style: ts(10, w7, c.teal)),
              const SizedBox(height: 5),
              Text(booking.reference, style: ts(30, w7, c.ink)),
              const SizedBox(height: 14),
              for (final (i, leg) in booking.legs.indexed) LegCard(leg, isReturn: i == 1),
              const SizedBox(height: 8),
              for (final (i, p) in booking.passengers.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    children: [
                      Expanded(child: Text(p.name, style: ts(13, w6, c.muted))),
                      Text(booking.legs.map((l) => l.seats[i]).join(' / '), style: ts(13, w7, c.ink)),
                    ],
                  ),
                ),
              Divider(height: 8, color: c.line),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text('Amount paid', style: ts(15, w7, c.muted))),
                  Text(rupees(booking.fare.total), style: ts(23, w7, c.teal)),
                ],
              ),
              const SizedBox(height: 14),
              Text('Prototype ticket · Demo data only', style: ts(11, w6, c.muted)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        TpButton('Back to bookings', onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.bookings)),
      ],
    );
  }
}

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    return NavyPage(
      kicker: 'TWOPAY  /  TRIPS',
      title: 'Bookings',
      subtitle: 'View your demo itineraries and booking references.',
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 24),
      children: [
        for (final b in ref.watch(bookingsProvider))
          Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Tap(
              onTap: () => Navigator.pushNamed(context, AppRoutes.ticket, arguments: b),
              color: c.card,
              border: c.line,
              padding: const EdgeInsets.fromLTRB(14, 10, 17, 22),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.roundTrip
                              ? 'ROUND TRIP · ${b.legs.first.date.day}–${b.legs.last.date.day} DEC'
                              : 'ONE WAY · ${b.legs.first.date.day} DEC',
                          style: ts(10, w7, c.teal),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text.rich(
                            TextSpan(
                              style: ts(16, w7, c.ink),
                              children: [
                                TextSpan(text: '${b.legs.first.from.city} '),
                                if (b.roundTrip)
                                  WidgetSpan(alignment: PlaceholderAlignment.middle, child: TpIcon(TpIcons.swap, color: c.ink, size: 15))
                                else
                                  const TextSpan(text: '→'),
                                TextSpan(text: ' ${b.legs.first.to.city}'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text('${b.reference} · ${b.passengers.length} adults · Demo', style: ts(11.5, w6, c.muted)),
                      ],
                    ),
                  ),
                  Text('›', style: ts(22, w7, c.teal)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
        TpButton('Search flights', arrow: true, onTap: () => Navigator.pushNamed(context, AppRoutes.flights)),
        const SizedBox(height: 14),
        TpButton('Bus demo', kind: ButtonKind.mint, onTap: () => Navigator.pushNamed(context, AppRoutes.buses)),
      ],
    );
  }
}
