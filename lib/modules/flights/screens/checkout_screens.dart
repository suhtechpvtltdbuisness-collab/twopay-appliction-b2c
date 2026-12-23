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
import '../providers/flights_provider.dart';
import 'leg_card.dart';

class PassengersScreen extends ConsumerStatefulWidget {
  const PassengersScreen({super.key});

  @override
  ConsumerState<PassengersScreen> createState() => _PassengersScreenState();
}

class _PassengersScreenState extends ConsumerState<PassengersScreen> {
  late String _email = ref.read(flightsProvider).contact.email;
  late String _mobile = ref.read(flightsProvider).contact.mobile.isNotEmpty
      ? ref.read(flightsProvider).contact.mobile
      : ref.read(authProvider) ?? '';

  /// Rebuilds the name fields after a saved passenger fills them.
  int _filled = 0;

  Future<void> _useSaved(int index) async {
    await attempt(context, () async {
      final saved = await ref.read(repositoryProvider).passengers();
      if (!mounted) return;
      if (saved.isEmpty) return showMessage(context, 'No saved passengers yet');
      final labels = [for (final (i, p) in saved.indexed) '${i + 1}. ${p.name} · ${p.age}'];
      final v = await pickOption(context, 'Saved passengers', labels);
      if (v == null) return;
      final p = saved[labels.indexOf(v)];
      final current = ref.read(flightsProvider).travellers[index];
      ref.read(flightsProvider.notifier).setTraveller(index, current.copyWith(name: p.name, gender: p.gender));
      setState(() => _filled++);
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(flightsProvider);
    final flights = ref.read(flightsProvider.notifier);
    final c = context.c;

    Widget card(Key key, String label, String value, ValueChanged<String> onChanged, {String note = '', TextInputType keyboard = TextInputType.text, bool mobile = false}) => InputCard(
      key: key,
      label: label,
      initial: value,
      note: note,
      mobile: mobile,
      keyboard: keyboard,
      onChanged: onChanged,
      labelStyle: ts(10, w7, c.teal),
      valueStyle: ts(16, w7, c.ink),
    );

    Traveller current(int i) => ref.read(flightsProvider).travellers[i];

    void review() {
      FocusScope.of(context).unfocus();
      final problem = flights.checkTravellers();
      if (problem != null) return showMessage(context, problem);
      if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(_email)) {
        return showMessage(context, 'Enter a valid email address');
      }
      if (!isValidMobile(_mobile)) {
        return showMessage(context, 'Enter a valid 10-digit mobile number');
      }
      flights.setContact(Contact(mobileDigits(_mobile), _email));
      Navigator.pushNamed(context, AppRoutes.fare);
    }

    return NavyPage(
      kicker: 'CHECKOUT  /  01',
      title: 'Passenger details',
      subtitle: 'Enter names as shown on government ID.',
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 24),
      children: [
        for (final (i, t) in d.travellers.indexed) ...[
          Row(
            children: [
              Expanded(child: Text('PASSENGER ${i + 1}', style: ts(12, w7, c.ink))),
              TextButton(onPressed: () => _useSaved(i), child: Text('Use saved', style: ts(12, w6, c.teal))),
            ],
          ),
          card(
            ValueKey('name-$i-$_filled'),
            'FULL NAME',
            t.name,
            (v) => flights.setTraveller(i, current(i).copyWith(name: v)),
            keyboard: TextInputType.name,
          ),
          InfoCard(
            label: 'DATE OF BIRTH',
            value: t.dob == null ? 'Select date of birth' : longDate(t.dob!),
            onTap: () async {
              final v = await pickDate(context, initial: t.dob ?? DateTime(1995), first: DateTime(1920), last: today());
              if (v != null) flights.setTraveller(i, current(i).copyWith(dob: v));
            },
          ),
          InfoCard(
            label: 'GENDER',
            value: t.gender.isEmpty ? 'Select gender' : sentence(t.gender),
            onTap: () async {
              final v = await pickOption(context, 'Select gender', genders);
              if (v != null) flights.setTraveller(i, current(i).copyWith(gender: v.toUpperCase()));
            },
          ),
        ],
        card(const ValueKey('email'), 'CONTACT EMAIL', _email, (v) => _email = v, note: 'Your ticket and receipt go to this address.', keyboard: TextInputType.emailAddress),
        card(const ValueKey('mobile'), 'CONTACT MOBILE', _mobile, (v) => _mobile = v, mobile: true),
        const Spacer(),
        const SizedBox(height: 16),
        TpButton('Review fare summary', arrow: true, onTap: review),
      ],
    );
  }
}

class FareScreen extends ConsumerStatefulWidget {
  const FareScreen({super.key});

  @override
  ConsumerState<FareScreen> createState() => _FareScreenState();
}

class _FareScreenState extends ConsumerState<FareScreen> {
  String _code = '';

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final d = ref.watch(flightsProvider);
    final flights = ref.read(flightsProvider.notifier);

    Widget line(String label, String amount) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(child: Text(label, style: ts(13.5, w6, c.muted))),
          Text(amount, style: ts(13.5, w7, c.ink)),
        ],
      ),
    );

    return NavyPage(
      kicker: 'CHECKOUT  /  02',
      title: 'Fare summary',
      subtitle: 'The booking confirms the final price.',
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 24),
      children: [
        for (final (i, leg) in d.legs.indexed) LegCard(leg, isReturn: i == 1),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 15, 14, 11),
          decoration: BoxDecoration(color: c.card, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Price breakdown · ${d.headLabel}', style: ts(16, w7, c.ink)),
              const SizedBox(height: 14),
              for (final leg in d.legs) line('${leg.offer.from} → ${leg.offer.to}', money(d.legFare(leg))),
              if (d.discountPaise > 0) line('Coupon ${d.offerCode}', money(-d.discountPaise)),
              Divider(height: 4, color: c.line),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: Text('Estimated total', style: ts(14, w7, c.muted))),
                  Text(money(d.total), style: ts(23, w7, c.teal)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        InputCard(
          label: 'COUPON CODE (OPTIONAL)',
          initial: d.offerCode,
          onChanged: (v) => _code = v.toUpperCase(),
          labelStyle: ts(10, w7, c.teal),
          valueStyle: ts(16, w7, c.ink),
        ),
        TpButton(d.offerCode.isEmpty ? 'Apply coupon' : 'Remove coupon', kind: ButtonKind.mint, onTap: () async {
          FocusScope.of(context).unfocus();
          if (d.offerCode.isNotEmpty) return flights.removeOffer();
          if (_code.isEmpty) return showMessage(context, 'Enter a coupon code');
          await attempt(context, () => flights.applyOffer(_code));
        }),
        const SizedBox(height: 25),
        TpButton('Continue to payment', arrow: true, onTap: () => Navigator.pushNamed(context, AppRoutes.flightPayment)),
      ],
    );
  }
}

/// Creates the booking, then pays each direction's order.
class FlightPaymentScreen extends ConsumerStatefulWidget {
  const FlightPaymentScreen({super.key});

  @override
  ConsumerState<FlightPaymentScreen> createState() => _FlightPaymentScreenState();
}

class _FlightPaymentScreenState extends ConsumerState<FlightPaymentScreen> {
  bool _loading = false;

  Future<void> _pay(String orderId) async {
    await Navigator.pushNamed(context, AppRoutes.review, arguments: orderId);
    if (mounted) ref.invalidate(orderProvider(orderId));
  }

  Future<void> _book() async {
    setState(() => _loading = true);
    final ok = await attempt(context, () => ref.read(flightsProvider.notifier).book());
    if (!mounted) return;
    setState(() => _loading = false);
    final legs = ref.read(flightsProvider).legs;
    if (ok && legs.length == 1) await _pay(legs.first.orderId);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final d = ref.watch(flightsProvider);
    final booked = d.legs.isNotEmpty && d.legs.every((l) => l.orderId.isNotEmpty);
    return NavyPage(
      kicker: 'CHECKOUT  /  03',
      title: 'Payment',
      subtitle: booked ? 'Booking created · pay to get your ticket.' : 'Confirm to create your booking.',
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 24),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
          decoration: BoxDecoration(color: c.mint, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(booked ? 'BOOKING' : 'ESTIMATED AMOUNT  /  INR', style: ts(11, w7, c.teal)),
              const SizedBox(height: 14),
              Text(booked ? 'Awaiting payment' : money(d.total), style: ts(booked ? 24 : 35, w7, c.ink)),
            ],
          ),
        ),
        const SizedBox(height: 25),
        for (final leg in d.legs)
          if (leg.orderId.isNotEmpty)
            ...asyncList(
              ref.watch(orderProvider(leg.orderId)),
              onRetry: () => ref.invalidate(orderProvider(leg.orderId)),
              data: (order) => [
                InfoCard(
                  label: '${leg.offer.from} → ${leg.offer.to}  ·  ${order.statusLabel.toUpperCase()}',
                  value: money(order.payablePaise),
                  note: order.canPay ? 'Tap to pay' : 'Tap to view',
                  onTap: () => order.canPay
                      ? _pay(order.id)
                      : Navigator.pushNamed(context, AppRoutes.ticket, arguments: order.id),
                ),
              ],
            ),
        const SizedBox(height: 33),
        if (booked)
          TpButton('View bookings', kind: ButtonKind.mint, onTap: () => Navigator.pushNamed(context, AppRoutes.bookings))
        else
          TpButton('Create booking', loading: _loading, onTap: _book),
      ],
    );
  }
}
