import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/demo_data.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import '../../auth/providers/auth_provider.dart';

/// Search, choose a bus, then seats, points and passengers on one screen.
class BusesScreen extends ConsumerStatefulWidget {
  const BusesScreen({super.key});

  @override
  ConsumerState<BusesScreen> createState() => _BusesScreenState();
}

class _BusesScreenState extends ConsumerState<BusesScreen> {
  static const _maxSeats = 6;

  String? _from, _to;
  DateTime _date = today().add(const Duration(days: 1));
  List<BusOffer>? _results;
  BusOffer? _bus;
  List<Seat> _map = const [];
  final Map<String, Traveller> _chosen = {};
  String? _boarding, _dropping;
  late String _mobile = ref.read(authProvider) ?? '';
  String _email = '';
  bool _loading = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _loading = true);
    await attempt(context, action);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _search() async {
    if (_from == null || _to == null) return showMessage(context, 'Choose both cities');
    if (_from == _to) return showMessage(context, 'Choose two different cities');
    await _run(() async {
      final results = await ref.read(repositoryProvider).searchBuses(from: _from!, to: _to!, date: apiDate(_date));
      if (mounted) setState(() => _results = results);
    });
  }

  Future<void> _open(BusOffer bus) => _run(() async {
    final map = await ref.read(repositoryProvider).busSeats(bus.quoteId);
    if (!mounted) return;
    setState(() {
      _bus = bus;
      _map = map;
      _chosen.clear();
      _boarding = null;
      _dropping = null;
    });
  });

  Future<void> _continue() async {
    FocusScope.of(context).unfocus();
    if (_chosen.isEmpty) return showMessage(context, 'Select a seat');
    if (_boarding == null) return showMessage(context, 'Select a boarding point');
    if (_dropping == null) return showMessage(context, 'Select a dropping point');
    for (final p in _chosen.values) {
      if (p.name.trim().isEmpty || p.gender.isEmpty || p.age == null || p.age! < 1) {
        return showMessage(context, 'Enter name, age and gender for seat ${p.seat}');
      }
    }
    if (!isValidMobile(_mobile)) return showMessage(context, 'Enter a valid 10-digit mobile number');
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(_email)) return showMessage(context, 'Enter a valid email address');
    await _run(() async {
      final id = await ref.read(repositoryProvider).bookBus(
        quoteId: _bus!.quoteId,
        boardingPoint: _boarding!,
        droppingPoint: _dropping!,
        passengers: _chosen.values.toList(),
        contact: Contact(mobileDigits(_mobile), _email),
      );
      if (mounted) Navigator.pushNamed(context, AppRoutes.review, arguments: id);
    });
  }

  /// Back walks through the steps before leaving the screen.
  void _back() {
    if (_bus != null) {
      setState(() => _bus = null);
    } else if (_results != null) {
      setState(() => _results = null);
    } else {
      goBack(context);
    }
  }

  Widget _field(String label, String value, VoidCallback onTap) {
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
                  Text(value, style: ts(15, w5, c.inkGreen)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _searchStep() => [
    ...asyncList(
      ref.watch(busCitiesProvider),
      onRetry: () => ref.invalidate(busCitiesProvider),
      data: (cities) => [
        _field('From', _from ?? 'Select city', () async {
          final v = await pickOption(context, 'From', cities);
          if (v != null) setState(() => _from = v);
        }),
        _field('To', _to ?? 'Select city', () async {
          final v = await pickOption(context, 'To', cities);
          if (v != null) setState(() => _to = v);
        }),
        _field('Travel date', longDate(_date), () async {
          final v = await pickDate(context, initial: _date, first: today(), last: today().add(const Duration(days: 365)));
          if (v != null) setState(() => _date = v);
        }),
        TpButton('Search buses', kind: ButtonKind.green, loading: _loading, onTap: _search),
      ],
    ),
  ];

  List<Widget> _resultStep() {
    final c = context.c;
    return [
      SectionTitle('$_from → $_to · ${shortDate(_date)}'),
      if (_results!.isEmpty) Text('No buses found for this date.', style: ts(13, w4, c.mutedGreen)),
      for (final b in _results!)
        RowCard(
          icon: TpIcons.bus,
          title: '${b.operator} · ${money(b.farePaise)}',
          subtitle: '${clock(b.departureAt)} → ${clock(b.arrivalAt)} · ${span(b.departureAt, b.arrivalAt)}',
          onTap: _loading ? null : () => _open(b),
        ),
      if (_loading) const Center(child: CircularProgressIndicator()),
    ];
  }

  List<Widget> _seatStep() {
    final c = context.c;
    final grey = c.surface == Colors.white ? const Color(0xFFD8DDDB) : const Color(0xFF38433E);
    final total = _map.where((s) => _chosen.containsKey(s.number)).fold(0, (sum, s) => sum + s.farePaise);

    Widget seat(Seat s) {
      final booked = !s.available;
      final chosen = _chosen.containsKey(s.number);
      return Semantics(
        button: !booked,
        selected: chosen,
        child: Tap(
          key: ValueKey('seat-${s.number}'),
          onTap: booked
              ? null
              : () {
                  if (!chosen && _chosen.length >= _maxSeats) return showMessage(context, 'Up to $_maxSeats seats');
                  setState(() => chosen ? _chosen.remove(s.number) : _chosen[s.number] = Traveller(seat: s.number));
                },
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

    void edit(String number, Traveller Function(Traveller) change) =>
        setState(() => _chosen[number] = change(_chosen[number]!));

    return [
      box(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${_bus!.operator} · seats', style: ts(15, w6, c.inkGreen)),
            const SizedBox(height: 8),
            Center(child: Wrap(spacing: 12, runSpacing: 6, children: [for (final s in _map) seat(s)])),
          ],
        ),
      ),
      box(Text('Green: Available   •   Grey: Booked${total > 0 ? '\nSelected fare ${money(total)}' : ''}', style: ts(14, w6, c.inkGreen))),
      _field('Boarding point', _boarding ?? 'Select boarding point', () async {
        final v = await pickOption(context, 'Select boarding point', _bus!.boardingPoints);
        if (v != null) setState(() => _boarding = v);
      }),
      _field('Dropping point', _dropping ?? 'Select dropping point', () async {
        final v = await pickOption(context, 'Select dropping point', _bus!.droppingPoints);
        if (v != null) setState(() => _dropping = v);
      }),
      for (final number in _chosen.keys) ...[
        SectionTitle('Passenger · seat $number'),
        InputCard(
          key: ValueKey('name-$number'),
          label: 'FULL NAME',
          initial: _chosen[number]!.name,
          keyboard: TextInputType.name,
          onChanged: (v) => edit(number, (p) => p.copyWith(name: v)),
          labelStyle: ts(12, w6, c.mutedGreen),
          valueStyle: ts(15, w5, c.inkGreen),
        ),
        InputCard(
          key: ValueKey('age-$number'),
          label: 'AGE',
          initial: _chosen[number]!.age?.toString() ?? '',
          keyboard: TextInputType.number,
          onChanged: (v) => edit(number, (p) => Traveller(name: p.name, gender: p.gender, seat: p.seat, age: int.tryParse(v))),
          labelStyle: ts(12, w6, c.mutedGreen),
          valueStyle: ts(15, w5, c.inkGreen),
        ),
        _field('Gender', _chosen[number]!.gender.isEmpty ? 'Select gender' : sentence(_chosen[number]!.gender), () async {
          final v = await pickOption(context, 'Gender of seat $number', genders);
          if (v != null) edit(number, (p) => p.copyWith(gender: v.toUpperCase()));
        }),
      ],
      InputCard(
        key: const ValueKey('bus-mobile'),
        label: 'CONTACT MOBILE',
        initial: _mobile,
        mobile: true,
        onChanged: (v) => _mobile = v,
        labelStyle: ts(12, w6, c.mutedGreen),
        valueStyle: ts(15, w5, c.inkGreen),
      ),
      InputCard(
        key: const ValueKey('bus-email'),
        label: 'CONTACT EMAIL',
        initial: _email,
        keyboard: TextInputType.emailAddress,
        onChanged: (v) => _email = v,
        labelStyle: ts(12, w6, c.mutedGreen),
        valueStyle: ts(15, w5, c.inkGreen),
      ),
      TpButton('Continue', kind: ButtonKind.green, loading: _loading, onTap: _continue),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (title, subtitle) = _bus != null
        ? ('Bus seats', 'Select your seat')
        : _results != null
        ? ('Bus results', 'Fares are per seat')
        : ('Buses', 'Search your route');
    return PopScope(
      canPop: _results == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 34, 0),
                child: Row(
                  children: [
                    PaleBackButton(onTap: _back),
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
                  children: _bus != null ? _seatStep() : _results != null ? _resultStep() : _searchStep(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
