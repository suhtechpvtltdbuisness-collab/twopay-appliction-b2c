import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/format.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import '../../../constants/app_defaults.dart';
import '../providers/buses_provider.dart';
import '../../../core/models/seat.dart';
import '../../../core/models/traveller.dart';
import '../providers/bus_booking_provider.dart';

/// Search, choose a bus, then seats, points and passengers on one screen.
class BusesScreen extends ConsumerStatefulWidget {
  const BusesScreen({super.key});

  @override
  ConsumerState<BusesScreen> createState() => _BusesScreenState();
}

class _BusesScreenState extends ConsumerState<BusesScreen> {
  Widget _field(String label, String? value, VoidCallback onTap, {String prompt = ''}) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Tap(
        onTap: onTap,
        color: c.card,
        border: c.greenLine,
        padding: const EdgeInsets.all(11),
        child: Row(
          children: [
            const SquareIcon(TpIcons.bus, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: ts(12, w6, c.mutedGreen)),
                  const SizedBox(height: 4),
                  Text(value ?? prompt, style: value == null ? placeholderStyle(ts(15, w5, c.inkGreen), c) : ts(15, w5, c.inkGreen)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _searchStep() {
    final state = ref.watch(busBookingProvider);
    final form = ref.read(busBookingProvider.notifier);
    return [
    ...asyncList(
      ref.watch(busCitiesProvider),
      onRetry: () => ref.invalidate(busCitiesProvider),
      data: (cities) => [
        _field('From', state.from, prompt: 'Select city', () async {
          final v = await pickOption(context, 'From', cities);
          if (v != null) form.setFrom(v);
        }),
        _field('To', state.to, prompt: 'Select city', () async {
          final v = await pickOption(context, 'To', cities);
          if (v != null) form.setTo(v);
        }),
        _field('Travel date', longDate(state.date), () async {
          final v = await pickDate(context, initial: state.date, first: today(), last: today().add(const Duration(days: 365)));
          if (v != null) form.setDate(v);
        }),
        TpButton('Search buses', kind: ButtonKind.green, loading: state.loading, onTap: form.search),
      ],
    ),
    ];
  }

  List<Widget> _resultStep() {
    final c = context.c;
    final state = ref.watch(busBookingProvider);
    final form = ref.read(busBookingProvider.notifier);
    return [
      SectionTitle('${state.from} → ${state.to} · ${shortDate(state.date)}'),
      if (state.results!.isEmpty) Text('No buses found for this date.', style: ts(13, w4, c.mutedGreen)),
      for (final b in state.results!)
        RowCard(
          icon: TpIcons.bus,
          title: '${b.operator} · ${money(b.farePaise)}',
          subtitle: '${clock(b.departureAt)} → ${clock(b.arrivalAt)} · ${span(b.departureAt, b.arrivalAt)}',
          onTap: state.loading ? null : () => form.open(b),
        ),
      if (state.loading) const Center(child: CircularProgressIndicator()),
    ];
  }

  List<Widget> _seatStep() {
    final c = context.c;
    final state = ref.watch(busBookingProvider);
    final form = ref.read(busBookingProvider.notifier);
    final grey = c.surface == Colors.white ? const Color(0xFFD8DDDB) : const Color(0xFF38433E);
    final total = state.seats.where((s) => state.chosen.containsKey(s.number)).fold(0, (sum, s) => sum + s.farePaise);

    Widget seat(Seat s) {
      final booked = !s.available;
      final chosen = state.chosen.containsKey(s.number);
      return Semantics(
        button: !booked,
        selected: chosen,
        child: Tap(
          key: ValueKey('seat-${s.number}'),
          onTap: booked ? null : () => form.toggleSeat(s.number),
          color: chosen ? c.green : booked ? grey : c.greenSoft,
          radius: 10,
          child: SizedBox(
            width: 56,
            height: 48,
            child: Center(child: Text(s.number, style: ts(13, w6, chosen ? Colors.white : booked ? c.mutedGreen : c.green))),
          ),
        ),
      );
    }

    Widget box(Widget child) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: c.card, border: Border.all(color: c.greenLine), borderRadius: BorderRadius.circular(14)),
      child: child,
    );

    return [
      box(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${state.bus!.operator} · seats', style: ts(15, w6, c.inkGreen)),
            const SizedBox(height: 8),
            Center(child: Wrap(spacing: 12, runSpacing: 6, children: [for (final s in state.seats) seat(s)])),
          ],
        ),
      ),
      box(Text('Green: Available   •   Grey: Booked${total > 0 ? '\nSelected fare ${money(total)}' : ''}', style: ts(14, w6, c.inkGreen))),
      _field('Boarding point', state.boarding, prompt: 'Select boarding point', () async {
        final v = await pickOption(context, 'Select boarding point', state.bus!.boardingPoints);
        if (v != null) form.setBoarding(v);
      }),
      _field('Dropping point', state.dropping, prompt: 'Select dropping point', () async {
        final v = await pickOption(context, 'Select dropping point', state.bus!.droppingPoints);
        if (v != null) form.setDropping(v);
      }),
      for (final number in state.chosen.keys) ...[
        SectionTitle('Passenger · seat $number'),
        InputCard(
          key: ValueKey('name-$number'),
          label: 'FULL NAME',
          hint: 'Rahul Sharma',
          initial: state.chosen[number]!.name,
          keyboard: TextInputType.name,
          onChanged: (v) => form.editPassenger(number, (p) => p.copyWith(name: v)),
          labelStyle: ts(12, w6, c.mutedGreen),
          valueStyle: ts(15, w5, c.inkGreen),
        ),
        InputCard(
          key: ValueKey('age-$number'),
          label: 'AGE',
          hint: '28',
          initial: state.chosen[number]!.age?.toString() ?? '',
          keyboard: TextInputType.number,
          onChanged: (v) => form.editPassenger(number, (p) => Traveller(name: p.name, gender: p.gender, seat: p.seat, age: int.tryParse(v))),
          labelStyle: ts(12, w6, c.mutedGreen),
          valueStyle: ts(15, w5, c.inkGreen),
        ),
        _field('Gender', state.chosen[number]!.gender.isEmpty ? null : sentence(state.chosen[number]!.gender), prompt: 'Select gender', () async {
          final v = await pickOption(context, 'Gender of seat $number', genders);
          if (v != null) form.editPassenger(number, (p) => p.copyWith(gender: v.toUpperCase()));
        }),
      ],
      InputCard(
        key: const ValueKey('bus-mobile'),
        label: 'CONTACT MOBILE',
        initial: form.mobile,
        mobile: true,
        onChanged: (v) => form.mobile = v,
        labelStyle: ts(12, w6, c.mutedGreen),
        valueStyle: ts(15, w5, c.inkGreen),
      ),
      InputCard(
        key: const ValueKey('bus-email'),
        label: 'CONTACT EMAIL',
        hint: 'rahul@example.com',
        initial: form.email,
        keyboard: TextInputType.emailAddress,
        onChanged: (v) => form.email = v,
        labelStyle: ts(12, w6, c.mutedGreen),
        valueStyle: ts(15, w5, c.inkGreen),
      ),
      TpButton('Continue', kind: ButtonKind.green, loading: state.loading, onTap: form.book),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final state = ref.watch(busBookingProvider);
    final back = ref.read(busBookingProvider.notifier).back;
    final (title, subtitle) = state.bus != null
        ? ('Bus seats', 'Select your seat')
        : state.results != null
        ? ('Bus results', 'Fares are per seat')
        : ('Buses', 'Search your route');
    return PopScope(
      canPop: state.results == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 34, 0),
                child: Row(
                  children: [
                    PaleBackButton(onTap: back),
                    const SizedBox(width: 17),
                    Expanded(child: Text('TRAVEL', style: ts(10, w7, c.green, spacing: 1.6))),
                    const SquareIcon(TpIcons.bus),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 30, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: ts(30, w7, c.inkGreen, height: 1.25)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: ts(14, w4, c.mutedGreen)),
                  ],
                ),
              ),
              Container(height: 1, color: c.greenLine),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: state.bus != null ? _seatStep() : state.results != null ? _resultStep() : _searchStep(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
