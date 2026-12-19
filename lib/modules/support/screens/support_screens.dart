import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_strings.dart';
import '../../../data/demo_data.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  Future<void> _copy(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) showMessage(context, '$value copied');
  }

  @override
  Widget build(BuildContext context) => GreenPage(
    kicker: 'HELP CENTRE',
    title: 'Support',
    subtitle: 'We are here to help',
    trailing: TpIcons.help,
    children: [
      const SectionTitle('Get in touch'),
      RowCard(icon: TpIcons.phone, title: 'Call us', subtitle: AppStrings.supportPhone, onTap: () => _copy(context, AppStrings.supportPhone)),
      RowCard(icon: TpIcons.mail, title: 'Email', subtitle: AppStrings.supportEmail, onTap: () => _copy(context, AppStrings.supportEmail)),
      RowCard(icon: TpIcons.ticket, title: 'Raise a ticket', vertical: 10, onTap: () => Navigator.pushNamed(context, AppRoutes.raiseTicket)),
      RowCard(icon: TpIcons.help, title: 'FAQs', vertical: 10, onTap: () => Navigator.pushNamed(context, AppRoutes.faqs)),
    ],
  );
}

class HelpCentreScreen extends StatelessWidget {
  const HelpCentreScreen({super.key});

  @override
  Widget build(BuildContext context) => NavyPage(
    kicker: 'SUPPORT',
    title: 'Help centre',
    subtitle: 'Common questions about your TwoPay demo.',
    children: [
      const InfoCard(label: 'FLIGHTS', value: 'How do I open my ticket?', note: 'Open Bookings and select your itinerary.'),
      const InfoCard(label: 'PAYMENTS', value: 'Was I charged?', note: 'No. All payments in this prototype are simulated.'),
      const InfoCard(label: 'SEATS', value: 'How are seats assigned?', note: 'Tap the outlined seats in passenger order.'),
      const SizedBox(height: 10),
      TpButton('Back to support', onTap: () => goBack(context)),
    ],
  );
}

class RaiseTicketScreen extends ConsumerStatefulWidget {
  const RaiseTicketScreen({super.key});

  @override
  ConsumerState<RaiseTicketScreen> createState() => _RaiseTicketScreenState();
}

class _RaiseTicketScreenState extends ConsumerState<RaiseTicketScreen> {
  String _category = 'Flight booking';
  String _message = 'I need help with my itinerary.';
  bool _loading = false;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_message.isEmpty) return showMessage(context, 'Type a message');
    setState(() => _loading = true);
    final reference = await ref.read(repositoryProvider).raiseTicket(_category, _message);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.requestRecorded, arguments: (reference, _category));
  }

  @override
  Widget build(BuildContext context) => NavyPage(
    kicker: 'SUPPORT',
    title: 'Raise a ticket',
    subtitle: 'Send a sample request for this demo.',
    children: [
      InfoCard(
        label: 'CATEGORY',
        value: _category,
        note: _category == 'Flight booking' ? 'Booking reference TP7K2Q' : 'Demo request',
        onTap: () async {
          final v = await pickOption(context, 'Select category', ['Flight booking', 'Bus booking', 'Recharge', 'Bill payment']);
          if (v != null) setState(() => _category = v);
        },
      ),
      InputCard(
        label: 'MESSAGE',
        initial: _message,
        note: '${passengers.first.name} · $contactEmail',
        labelStyle: ts(10, w7, context.c.teal),
        valueStyle: ts(16, w7, context.c.ink),
        onChanged: (v) => _message = v,
      ),
      const SizedBox(height: 10),
      TpButton('Submit demo request', loading: _loading, onTap: _submit),
    ],
  );
}

class RequestRecordedScreen extends StatelessWidget {
  final String reference, category;
  const RequestRecordedScreen({super.key, required this.reference, required this.category});

  @override
  Widget build(BuildContext context) => NavyPage(
    kicker: 'DEMO SUPPORT',
    title: 'Request recorded',
    subtitle: 'This prototype did not contact support.',
    children: [
      InfoCard(label: 'REFERENCE', value: reference, note: '$category · Demo request'),
      const SizedBox(height: 10),
      TpButton('Back to support', onTap: () => goBack(context)),
    ],
  );
}
