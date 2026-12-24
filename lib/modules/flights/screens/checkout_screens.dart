import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import '../providers/flights_provider.dart';
import 'leg_card.dart';
import '../../../constants/app_defaults.dart';
import '../../orders/providers/orders_provider.dart';
import '../../../core/models/traveller.dart';
import '../providers/fare_provider.dart';
import '../providers/flight_payment_provider.dart';
import '../providers/passenger_details_provider.dart';

class PassengersScreen extends ConsumerStatefulWidget {
  const PassengersScreen({super.key});

  @override
  ConsumerState<PassengersScreen> createState() => _PassengersScreenState();
}

class _PassengersScreenState extends ConsumerState<PassengersScreen> {
  @override
  Widget build(BuildContext context) {
    final d = ref.watch(flightsProvider);
    final flights = ref.read(flightsProvider.notifier);
    final filled = ref.watch(passengerDetailsProvider);
    final form = ref.read(passengerDetailsProvider.notifier);
    final c = context.c;

    Widget card(Key key, String label, String value, ValueChanged<String> onChanged, {String hint = '', String note = '', TextInputType keyboard = TextInputType.text, bool mobile = false}) => InputCard(
      key: key,
      label: label,
      hint: hint,
      initial: value,
      note: note,
      mobile: mobile,
      keyboard: keyboard,
      onChanged: onChanged,
      labelStyle: ts(10, w7, c.teal),
      valueStyle: ts(16, w7, c.ink),
    );

    Traveller current(int i) => ref.read(flightsProvider).travellers[i];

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
              TextButton(onPressed: () => form.useSaved(i), child: Text('Use saved', style: ts(12, w6, c.teal))),
            ],
          ),
          card(
            ValueKey('name-$i-$filled'),
            'FULL NAME',
            t.name,
            (v) => flights.setTraveller(i, current(i).copyWith(name: v)),
            hint: 'Rahul Sharma',
            keyboard: TextInputType.name,
          ),
          InfoCard(
            label: 'DATE OF BIRTH',
            value: t.dob == null ? 'Select date of birth' : longDate(t.dob!),
            placeholder: t.dob == null,
            onTap: () async {
              final v = await pickDate(context, initial: t.dob ?? DateTime(1995), first: DateTime(1920), last: today());
              if (v != null) flights.setTraveller(i, current(i).copyWith(dob: v));
            },
          ),
          InfoCard(
            label: 'GENDER',
            value: t.gender.isEmpty ? 'Select gender' : sentence(t.gender),
            placeholder: t.gender.isEmpty,
            onTap: () async {
              final v = await pickOption(context, 'Select gender', genders);
              if (v != null) flights.setTraveller(i, current(i).copyWith(gender: v.toUpperCase()));
            },
          ),
        ],
        card(const ValueKey('email'), 'CONTACT EMAIL', form.email, (v) => form.email = v, hint: 'rahul@example.com', note: 'Your ticket and receipt go to this address.', keyboard: TextInputType.emailAddress),
        card(const ValueKey('mobile'), 'CONTACT MOBILE', form.mobile, (v) => form.mobile = v, mobile: true),
        const Spacer(),
        const SizedBox(height: 16),
        TpButton('Review fare summary', arrow: true, onTap: form.review),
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
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final d = ref.watch(flightsProvider);
    ref.watch(fareProvider);
    final fare = ref.read(fareProvider.notifier);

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
          hint: 'Enter coupon code',
          initial: d.offerCode,
          onChanged: (v) => fare.code = v.toUpperCase(),
          labelStyle: ts(10, w7, c.teal),
          valueStyle: ts(16, w7, c.ink),
        ),
        TpButton(d.offerCode.isEmpty ? 'Apply coupon' : 'Remove coupon', kind: ButtonKind.mint, onTap: fare.toggleCoupon),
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
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final d = ref.watch(flightsProvider);
    final loading = ref.watch(flightPaymentProvider);
    final payment = ref.read(flightPaymentProvider.notifier);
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
                      ? payment.pay(order.id)
                      : Navigator.pushNamed(context, AppRoutes.ticket, arguments: order.id),
                ),
              ],
            ),
        const SizedBox(height: 33),
        if (booked)
          TpButton('View bookings', kind: ButtonKind.mint, onTap: () => Navigator.pushNamed(context, AppRoutes.bookings))
        else
          TpButton('Create booking', loading: loading, onTap: payment.book),
      ],
    );
  }
}
