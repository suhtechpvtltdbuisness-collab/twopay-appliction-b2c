import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/demo_data.dart';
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
    final flight = (leg == 0 ? d.outbound : d.inbound)!;
    final seats = flight.seats;
    final complete = seats.length == d.travellers.length;
    final word = leg == 0 ? 'outbound' : 'return';
    final demo = leg == 0 ? const ['12A', '12B'] : const ['8D', '8E'];
    final suggested = complete ? null : demo.where((s) => !seats.contains(s)).firstOrNull;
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
            Text('${flight.from.code} → ${flight.to.code}', style: sub),
            Text('${flight.flight.airline} · ${flight.flight.number}', style: sub),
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
        SeatMap(
          occupied: leg == 0 ? outboundOccupied : returnOccupied,
          selected: seats,
          suggested: suggested,
          onTap: (s) => flights.toggleSeat(s, leg: leg),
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
              for (final (i, p) in d.travellers.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Expanded(child: Text('0${i + 1}  ${p.name}', style: ts(12.5, w6, c.muted))),
                      Text(i < seats.length ? seats[i] : 'Not selected', style: ts(12.5, w7, i < seats.length ? c.teal : c.muted)),
                    ],
                  ),
                ),
              Divider(height: 9, color: c.line),
              Row(
                children: [
                  Expanded(child: Text('Seat charges · $word', style: ts(13, w7, c.ink))),
                  Text(rupees(flight.seatCharges), style: ts(17, w7, c.teal)),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                suggested != null ? 'Demo: tap outlined seat $suggested.' : complete ? 'Both travellers have seats.' : 'Choose one more seat.',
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
          !complete ? 'Select a seat for each traveller' : leg == 0 && d.roundTrip ? 'Confirm outbound seats' : 'Continue to passenger details',
          onTap: complete ? next : null,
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
    final leg = d.outbound!;
    return NavyPage(
      back: false,
      kicker: 'TWOPAY  /  SAVED SEATS',
      title: 'Saved outbound seats',
      titleSize: 26,
      subtitle: '${leg.flight.airline} ${leg.flight.number}   ·   ${leg.from.code} → ${leg.to.code}   ·   ${shortDate(leg.date).split(', ').last.replaceAll(' 2026', '')}',
      padding: const EdgeInsets.fromLTRB(24, 21, 24, 24),
      children: [
        SeatMap(occupied: outboundOccupied, selected: leg.seats),
        const SizedBox(height: 17),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              for (final (i, p) in d.travellers.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: [
                      Expanded(child: Text(p.name, style: ts(15, w7, c.ink))),
                      Text(i < leg.seats.length ? leg.seats[i] : '—', style: ts(15, w7, c.teal)),
                    ],
                  ),
                ),
              Row(
                children: [
                  Expanded(child: Text('Outbound seat charges', style: ts(13, w6, c.muted))),
                  Text(rupees(leg.seatCharges), style: ts(15, w7, c.teal)),
                ],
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
