import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/demo_data.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import '../providers/flights_provider.dart';
import 'leg_card.dart';

class PassengersScreen extends ConsumerStatefulWidget {
  const PassengersScreen({super.key});

  @override
  ConsumerState<PassengersScreen> createState() => _PassengersScreenState();
}

class _PassengersScreenState extends ConsumerState<PassengersScreen> {
  String _email = contactEmail;
  String _mobile = demoMobile;

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(flightsProvider);

    final c = context.c;
    Widget card(String label, String value, String note, ValueChanged<String> onChanged, {TextInputType keyboard = TextInputType.text, bool mobile = false}) => InputCard(
      key: ValueKey(label),
      label: label,
      initial: value,
      note: note,
      mobile: mobile,
      keyboard: keyboard,
      onChanged: onChanged,
      labelStyle: ts(10, w7, c.teal),
      valueStyle: ts(16, w7, c.ink),
    );

    void review() {
      FocusScope.of(context).unfocus();
      if (ref.read(flightsProvider).travellers.any((p) => p.name.isEmpty)) {
        return showMessage(context, 'Enter both passenger names');
      }
      if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(_email)) {
        return showMessage(context, 'Enter a valid email address');
      }
      if (!isValidMobile(_mobile)) {
        return showMessage(context, 'Enter a valid 10-digit mobile number');
      }
      Navigator.pushNamed(context, AppRoutes.fare);
    }

    return NavyPage(
      kicker: 'CHECKOUT  /  01',
      title: 'Passenger details',
      subtitle: 'Review the names and seats for both travellers.',
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 24),
      children: [
        for (final (i, p) in d.travellers.indexed)
          card(
            'ADULT 0${i + 1}  ·  AS SHOWN ON ID',
            p.name,
            [
              if (d.outbound != null) 'Outbound ${d.outbound!.seats[i]}',
              if (d.roundTrip && d.inbound != null) 'Return ${d.inbound!.seats[i]}',
            ].join('  ·  '),
            (v) => ref.read(flightsProvider.notifier).renameTraveller(i, v),
            keyboard: TextInputType.name,
          ),
        card('CONTACT EMAIL', _email, 'Your ticket and receipt go to this address.', (v) => _email = v, keyboard: TextInputType.emailAddress),
        card('CONTACT MOBILE', _mobile, 'Demo contact details', (v) => _mobile = v, mobile: true),
        const Spacer(),
        const SizedBox(height: 16),
        TpButton('Review fare summary', arrow: true, onTap: review),
        const SizedBox(height: 64),
      ],
    );
  }
}

class FareScreen extends ConsumerWidget {
  const FareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final d = ref.watch(flightsProvider);
    final fare = d.fare;

    Widget line(String label, int amount) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(child: Text(label, style: ts(13.5, w6, c.muted))),
          Text(rupees(amount), style: ts(13.5, w7, c.ink)),
        ],
      ),
    );

    return NavyPage(
      kicker: 'CHECKOUT  /  02',
      title: 'Fare summary',
      subtitle: 'All charges are included in the total shown.',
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
              Text('Price breakdown · ${d.travellers.length} adults', style: ts(16, w7, c.ink)),
              const SizedBox(height: 14),
              line('Base fare', fare.base),
              line('GST on base fare (5%)', fare.gst),
              line('Convenience fee', fare.convenience),
              line('Seat charges', fare.seats),
              Divider(height: 4, color: c.line),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: Text('Total payable', style: ts(14, w7, c.muted))),
                  Text(rupees(fare.total), style: ts(23, w7, c.teal)),
                ],
              ),
              const SizedBox(height: 7),
              Text('Demo prices in INR', style: ts(11, w6, c.muted)),
            ],
          ),
        ),
        const SizedBox(height: 37),
        TpButton('Continue to payment', arrow: true, onTap: () => Navigator.pushNamed(context, AppRoutes.flightPayment)),
      ],
    );
  }
}

class FlightPaymentScreen extends ConsumerStatefulWidget {
  const FlightPaymentScreen({super.key});

  @override
  ConsumerState<FlightPaymentScreen> createState() => _FlightPaymentScreenState();
}

class _FlightPaymentScreenState extends ConsumerState<FlightPaymentScreen> {
  bool _loading = false;

  Future<void> _pay() async {
    setState(() => _loading = true);
    final booking = await ref.read(flightsProvider.notifier).pay();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.confirmed, ModalRoute.withName(AppRoutes.home), arguments: booking);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final total = rupees(ref.watch(flightsProvider).fare.total);
    return NavyPage(
      kicker: 'CHECKOUT  /  03',
      title: 'Payment',
      subtitle: 'Simulated checkout · no money will be charged.',
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 24),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
          decoration: BoxDecoration(color: c.mint, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('AMOUNT DUE  /  INR', style: ts(11, w7, c.teal)),
              const SizedBox(height: 14),
              Text(total, style: ts(35, w7, c.ink)),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const InfoCard(label: 'SELECTED METHOD', value: '●  UPI', note: 'Demo UPI · no personal payment details required.'),
        const SizedBox(height: 5),
        Text('Cards, net banking and wallet are not used in this flight demo.', style: ts(13, w6, c.muted)),
        const SizedBox(height: 33),
        TpButton('Simulate payment  ·  $total', loading: _loading, onTap: _pay),
      ],
    );
  }
}
