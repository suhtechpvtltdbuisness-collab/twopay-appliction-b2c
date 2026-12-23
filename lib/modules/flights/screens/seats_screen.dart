import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/ui.dart';
import '../providers/flights_provider.dart';
import 'seat_map.dart';

class SeatsScreen extends ConsumerWidget {
  final int leg;
  const SeatsScreen({super.key, required this.leg});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final d = ref.watch(flightsProvider);
    final flights = ref.read(flightsProvider.notifier);
    final flight = leg == 0 ? d.outbound : d.inbound;
    // The draft is cleared when the search changes or the session ends.
    if (flight == null) return const Scaffold(body: SizedBox.shrink());
    final seats = [for (final s in flight.seats) s.number];
    final map = ref.watch(flightSeatsProvider(flight.offer.quoteId));
    final complete = seats.length == d.seatCount;
    // Choosing seats is optional: take one for everybody, or none.
    final canContinue = complete || seats.isEmpty;
    final word = leg == 0 ? 'outbound' : 'return';
    final extra = flight.seats.fold(0, (s, seat) => s + seat.farePaise - flight.offer.farePaise);
    final sub = ts(12.5, w6, c.onNavySub);

    Widget legend(Color fill, Color border, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: fill, border: Border.all(color: border), borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 5),
        Text(text, style: ts(11, w6, c.muted)),
      ],
    );

    void next() {
      if (leg == 0 && d.roundTrip) {
        Navigator.pushNamed(context, AppRoutes.results, arguments: 1);
      } else {
        Navigator.pushNamed(context, AppRoutes.passengers);
      }
    }

    return NavyPage(
      kicker: 'SEATS  /  ${leg == 1 ? 'RETURN' : d.roundTrip ? 'OUTBOUND' : 'ONE WAY'}',
      title: 'Choose $word seats',
      titleSize: 26,
      headerFooter: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${flight.offer.from} → ${flight.offer.to}', style: sub),
            Text('${flight.offer.airline} · ${flight.offer.number}', style: sub),
          ],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
      children: [
        Wrap(
          spacing: 20,
          runSpacing: 6,
          children: [
            legend(c.card, const Color(0xFF9DBFB4), 'Available'),
            legend(const Color(0xFF17644F), const Color(0xFF17644F), 'Selected'),
            legend(c.line.withValues(alpha: 0.55), c.line, 'Occupied'),
            legend(Palette.premium, Palette.premiumLine, 'Premium'),
          ],
        ),
        const SizedBox(height: 12),
        ...asyncList(
          map,
          onRetry: () => ref.invalidate(flightSeatsProvider(flight.offer.quoteId)),
          data: (list) => [
            if (list.isEmpty)
              const InfoCard(label: 'SEATS', value: 'Seat selection is not available', note: 'The airline assigns seats at check-in.')
            else
              SeatMap(
                seats: list,
                selected: seats,
                baseFarePaise: flight.offer.farePaise,
                onTap: (s) => flights.toggleSeat(s, leg: leg),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 5, 14, 8),
          decoration: BoxDecoration(color: c.card, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(18)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 32,
                child: Row(
                  children: [
                    Expanded(child: Text('Your seats', style: ts(16, w7, c.ink))),
                    if (seats.isNotEmpty)
                      Tap(
                        onTap: () => flights.clearSeats(leg: leg),
                        color: c.mint,
                        radius: 10,
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                        child: Text('Clear', style: ts(13.5, w6, c.teal)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              for (var i = 0; i < d.seatCount; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Expanded(child: Text('0${i + 1}  ${d.travellers[i].name.isEmpty ? 'Passenger ${i + 1}' : d.travellers[i].name}', style: ts(12.5, w6, c.muted))),
                      Text(i < seats.length ? seats[i] : 'Not selected', style: ts(12.5, w7, i < seats.length ? c.teal : c.muted)),
                    ],
                  ),
                ),
              Divider(height: 9, color: c.line),
              Row(
                children: [
                  Expanded(child: Text('Extra seat charges · $word', style: ts(13, w7, c.ink))),
                  Text(money(extra), style: ts(17, w7, c.teal)),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                complete ? 'Every traveller has a seat.' : seats.isEmpty ? 'Seats are optional.' : 'Choose ${d.seatCount - seats.length} more, or clear.',
                style: ts(11, w6, c.muted),
              ),
            ],
          ),
        ),
        const Spacer(),
        const SizedBox(height: 6),
        if (leg == 1) ...[
          Tap(
            onTap: () => Navigator.pushNamed(context, AppRoutes.savedSeats),
            color: c.mint,
            radius: 10,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Center(child: Text('View saved outbound seats', style: ts(13.5, w6, c.teal))),
          ),
          const SizedBox(height: 7),
        ],
        TpButton(
          !canContinue
              ? 'Select a seat for each traveller'
              : seats.isEmpty
              ? 'Continue without seats'
              : leg == 0 && d.roundTrip
              ? 'Confirm outbound seats'
              : 'Continue to passenger details',
          onTap: canContinue ? next : null,
        ),
      ],
    );
  }
}

/// Read-only view of the outbound seats during the return step.
class SavedSeatsScreen extends ConsumerWidget {
  const SavedSeatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final d = ref.watch(flightsProvider);
    final leg = d.outbound;
    if (leg == null) return const Scaffold(body: SizedBox.shrink());
    final map = ref.watch(flightSeatsProvider(leg.offer.quoteId));
    return NavyPage(
      back: false,
      kicker: 'TWOPAY  /  SAVED SEATS',
      title: 'Saved outbound seats',
      titleSize: 26,
      subtitle: '${leg.offer.airline} ${leg.offer.number}   ·   ${leg.offer.from} → ${leg.offer.to}   ·   ${shortDate(ist(leg.offer.departureAt))}',
      padding: const EdgeInsets.fromLTRB(24, 21, 24, 24),
      children: [
        ...asyncList(
          map,
          onRetry: () => ref.invalidate(flightSeatsProvider(leg.offer.quoteId)),
          data: (list) => [
            SeatMap(seats: list, selected: [for (final s in leg.seats) s.number], baseFarePaise: leg.offer.farePaise),
          ],
        ),
        const SizedBox(height: 17),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              if (leg.seats.isEmpty) Text('No seats chosen', style: ts(13, w6, c.muted)),
              for (final s in leg.seats)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: [
                      Expanded(child: Text(s.number, style: ts(15, w7, c.ink))),
                      Text(money(s.farePaise), style: ts(15, w7, c.teal)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        TpButton('Resume return step', arrow: true, onTap: () => goBack(context)),
      ],
    );
  }
}
