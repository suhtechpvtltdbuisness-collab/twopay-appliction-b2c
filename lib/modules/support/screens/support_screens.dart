import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_strings.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  Future<void> _copy(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) showMessage(context, '$value copied');
  }

  @override
  Widget build(BuildContext context) {
    void open(String route) => Navigator.pushNamed(context, route);
    return GreenPage(
      kicker: 'HELP CENTRE',
      title: 'Support',
      subtitle: 'We are here to help',
      trailing: TpIcons.help,
      children: [
        const SectionTitle('Get in touch'),
        RowCard(icon: TpIcons.phone, title: 'Call us', subtitle: AppStrings.supportPhone, onTap: () => _copy(context, AppStrings.supportPhone)),
        RowCard(icon: TpIcons.mail, title: 'Email', subtitle: AppStrings.supportEmail, onTap: () => _copy(context, AppStrings.supportEmail)),
        RowCard(icon: TpIcons.ticket, title: 'Raise a ticket', vertical: 10, onTap: () => open(AppRoutes.raiseTicket)),
        RowCard(icon: TpIcons.clock, title: 'My tickets', vertical: 10, onTap: () => open(AppRoutes.myTickets)),
        RowCard(icon: TpIcons.zap, title: 'Bill complaints', vertical: 10, onTap: () => open(AppRoutes.complaints)),
        RowCard(icon: TpIcons.mail, title: 'Send us a message', vertical: 10, onTap: () => open(AppRoutes.contactUs)),
        RowCard(icon: TpIcons.help, title: 'FAQs', vertical: 10, onTap: () => open(AppRoutes.faqs)),
      ],
    );
  }
}

class HelpCentreScreen extends ConsumerWidget {
  const HelpCentreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => NavyPage(
    kicker: 'SUPPORT',
    title: 'Help centre',
    subtitle: 'Common questions about TwoPay.',
    children: [
      ...asyncList(
        ref.watch(faqsProvider),
        onRetry: () => ref.invalidate(faqsProvider),
        data: (faqs) => [for (final f in faqs) InfoCard(label: 'FAQ', value: f.question, note: f.answer)],
      ),
      const SizedBox(height: 10),
      TpButton('Back to support', onTap: () => goBack(context)),
    ],
  );
}

InputCard _input(BuildContext context, String label, ValueChanged<String> onChanged, {String initial = '', TextInputType keyboard = TextInputType.text, bool mobile = false, Key? key}) => InputCard(
  key: key ?? ValueKey(label),
  label: label,
  initial: initial,
  keyboard: keyboard,
  mobile: mobile,
  onChanged: onChanged,
  labelStyle: ts(10, w7, context.c.teal),
  valueStyle: ts(16, w7, context.c.ink),
);

class RaiseTicketScreen extends ConsumerStatefulWidget {
  const RaiseTicketScreen({super.key});

  @override
  ConsumerState<RaiseTicketScreen> createState() => _RaiseTicketScreenState();
}

class _RaiseTicketScreenState extends ConsumerState<RaiseTicketScreen> {
  String _category = 'Flight booking';
  String _reference = '';
  String _message = '';
  bool _loading = false;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_message.isEmpty) return showMessage(context, 'Type a message');
    setState(() => _loading = true);
    await attempt(context, () async {
      final id = await ref.read(repositoryProvider).raiseTicket(
        _category,
        [_message, if (_reference.isNotEmpty) '\nBooking / Transaction ID: $_reference'].join('\n'),
      );
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.requestRecorded, arguments: (id, _category));
      }
    });
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => NavyPage(
    kicker: 'SUPPORT',
    title: 'Raise a ticket',
    subtitle: 'Tell us what went wrong.',
    children: [
      InfoCard(
        label: 'CATEGORY',
        value: _category,
        onTap: () async {
          final v = await pickOption(context, 'Select category', ['Flight booking', 'Bus booking', 'Recharge', 'Bill payment']);
          if (v != null) setState(() => _category = v);
        },
      ),
      _input(context, 'BOOKING / TRANSACTION ID (OPTIONAL)', (v) => _reference = v),
      _input(context, 'MESSAGE', (v) => _message = v),
      const SizedBox(height: 10),
      TpButton('Submit request', loading: _loading, onTap: _submit),
    ],
  );
}

class RequestRecordedScreen extends StatelessWidget {
  final String reference, category;
  const RequestRecordedScreen({super.key, required this.reference, required this.category});

  @override
  Widget build(BuildContext context) => NavyPage(
    kicker: 'SUPPORT',
    title: 'Request recorded',
    subtitle: 'The support team has received your request.',
    children: [
      InfoCard(label: 'TICKET', value: reference, note: category),
      const SizedBox(height: 10),
      TpButton('View ticket', onTap: () => Navigator.pushNamed(context, AppRoutes.ticketDetail, arguments: reference)),
      const SizedBox(height: 12),
      TpButton('Back to support', kind: ButtonKind.mint, onTap: () => goBack(context)),
    ],
  );
}

class MyTicketsScreen extends ConsumerWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => NavyPage(
    kicker: 'SUPPORT',
    title: 'My tickets',
    subtitle: 'Your support requests.',
    children: asyncList(
      ref.watch(ticketsProvider),
      onRetry: () => ref.invalidate(ticketsProvider),
      data: (tickets) => [
        if (tickets.isEmpty) Text('You have not raised any tickets yet.', style: ts(13, w6, context.c.muted)),
        for (final t in tickets)
          InfoCard(
            label: sentence(t.status).toUpperCase(),
            value: t.subject,
            note: t.createdAt == null ? '' : longDate(ist(t.createdAt!)),
            onTap: () => Navigator.pushNamed(context, AppRoutes.ticketDetail, arguments: t.id),
          ),
      ],
    ),
  );
}

class TicketDetailScreen extends ConsumerWidget {
  final String id;
  const TicketDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) => NavyPage(
    kicker: 'SUPPORT',
    title: 'Ticket',
    subtitle: id,
    children: asyncList(
      ref.watch(ticketProvider(id)),
      onRetry: () => ref.invalidate(ticketProvider(id)),
      data: (t) => [
        InfoCard(label: sentence(t.status).toUpperCase(), value: t.subject, note: t.createdAt == null ? '' : longDate(ist(t.createdAt!))),
        InfoCard(label: 'YOUR MESSAGE', value: t.message, valueSize: 14),
        for (final reply in t.replies) InfoCard(label: 'REPLY', value: reply, valueSize: 14, tinted: true),
      ],
    ),
  );
}

class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key});

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  String _name = '', _email = '', _subject = '', _message = '';
  bool _loading = false;

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    if (_name.isEmpty || _subject.isEmpty || _message.isEmpty) return showMessage(context, 'Fill in every field');
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(_email)) return showMessage(context, 'Enter a valid email address');
    setState(() => _loading = true);
    await attempt(context, () async {
      await ref.read(repositoryProvider).contact(name: _name, email: _email, subject: _subject, message: _message);
      if (!mounted) return;
      goBack(context);
      showMessage(context, 'Your message was sent.');
    });
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => NavyPage(
    kicker: 'SUPPORT',
    title: 'Contact us',
    subtitle: 'Send us a message.',
    children: [
      _input(context, 'NAME', (v) => _name = v, keyboard: TextInputType.name),
      _input(context, 'EMAIL', (v) => _email = v, keyboard: TextInputType.emailAddress),
      _input(context, 'SUBJECT', (v) => _subject = v),
      _input(context, 'MESSAGE', (v) => _message = v),
      TpButton('Send message', loading: _loading, onTap: _send),
    ],
  );
}

/// Bharat Connect complaints: find a transaction, raise and track.
class ComplaintsScreen extends ConsumerStatefulWidget {
  final String txnRefId;
  const ComplaintsScreen({super.key, this.txnRefId = ''});

  @override
  ConsumerState<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends ConsumerState<ComplaintsScreen> {
  late String _txn = widget.txnRefId;
  String _disposition = '', _description = '';
  String _trackId = '';
  Complaint? _tracked;

  String _mobile = '', _otp = '';
  OtpRequest? _lookup;
  List<BillTransaction>? _found;

  /// Rebuilds the transaction id field when a search result fills it.
  int _picked = 0;
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    await attempt(context, action);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _raise() async {
    if (_txn.isEmpty) return showMessage(context, 'Enter the B-Connect transaction ID');
    if (_disposition.isEmpty) return showMessage(context, 'Choose a reason');
    if (_description.isEmpty) return showMessage(context, 'Describe the problem');
    await _run(() async {
      final id = await ref.read(repositoryProvider).raiseComplaint(txnRefId: _txn, disposition: _disposition, description: _description);
      ref.invalidate(complaintsProvider);
      if (mounted) showMessage(context, 'Complaint registered: $id');
    });
  }

  Future<void> _sendOtp() async {
    if (!isValidMobile(_mobile)) return showMessage(context, 'Enter a valid 10-digit mobile number');
    await _run(() async {
      final request = await ref.read(repositoryProvider).sendLookupOtp(mobileDigits(_mobile));
      if (!mounted) return;
      setState(() {
        _lookup = request;
        _otp = request.devOtp;
        _found = null;
      });
    });
  }

  /// Payments of the last 90 days for the verified number.
  Future<void> _search() async {
    if (_otp.length != 6) return showMessage(context, 'Enter the 6-digit OTP');
    await _run(() async {
      final repository = ref.read(repositoryProvider);
      final token = await repository.verifyLookupOtp(_lookup!.requestId, _otp);
      final found = await repository.billTransactions(
        mobile: mobileDigits(_mobile),
        from: apiDate(today().subtract(const Duration(days: 90))),
        to: apiDate(today()),
        lookupToken: token,
      );
      if (!mounted) return;
      setState(() {
        _found = found.where((t) => t.txnRefId.isNotEmpty).toList();
        _lookup = null;
      });
    });
  }

  Widget _complaint(Complaint c) => InfoCard(
    label: c.status.isEmpty ? 'COMPLAINT' : sentence(c.status).toUpperCase(),
    value: c.complaintId,
    note: [c.disposition, if (c.assignedTo.isNotEmpty) 'Assigned to ${c.assignedTo}'].where((e) => e.isNotEmpty).join('\n'),
  );

  @override
  Widget build(BuildContext context) => NavyPage(
    kicker: 'BHARAT CONNECT',
    title: 'Bill complaints',
    subtitle: 'Raise and track complaints.',
    children: [
      _input(context, 'B-CONNECT TRANSACTION ID', (v) => _txn = v, initial: _txn, key: ValueKey('txn-$_picked')),
      InfoCard(
        label: 'REASON',
        value: _disposition.isEmpty ? 'Select a reason' : _disposition,
        valueSize: 14,
        onTap: () => attempt(context, () async {
          final reasons = await ref.read(repositoryProvider).complaintDispositions();
          if (!context.mounted) return;
          final v = await pickOption(context, 'Select a reason', reasons);
          if (v != null) setState(() => _disposition = v);
        }),
      ),
      _input(context, 'DESCRIPTION', (v) => _description = v),
      TpButton('Register complaint', loading: _busy, onTap: _raise),
      const SizedBox(height: 24),
      _input(context, 'FIND TRANSACTION BY MOBILE', (v) => _mobile = v, mobile: true),
      if (_lookup == null)
        TpButton('Send OTP', kind: ButtonKind.mint, onTap: _sendOtp)
      else ...[
        _input(context, 'OTP', (v) => _otp = v, initial: _otp, keyboard: TextInputType.number),
        TpButton('Verify and search', kind: ButtonKind.mint, onTap: _search),
      ],
      const SizedBox(height: 10),
      if (_found case final found?) ...[
        if (found.isEmpty) const InfoCard(label: 'SEARCH', value: 'No payments found'),
        for (final t in found)
          InfoCard(
            label: t.biller.isEmpty ? 'TRANSACTION' : t.biller,
            value: t.txnRefId,
            note: [if (t.amountPaise != null) money(t.amountPaise!), if (t.status.isNotEmpty) sentence(t.status), 'Tap to use'].join(' · '),
            onTap: () => setState(() {
              _txn = t.txnRefId;
              _picked++;
            }),
          ),
      ],
      const SizedBox(height: 24),
      _input(context, 'TRACK BY COMPLAINT ID', (v) => _trackId = v),
      TpButton('Track', kind: ButtonKind.mint, onTap: () {
        if (_trackId.isEmpty) return showMessage(context, 'Enter the complaint ID');
        _run(() async {
          final c = await ref.read(repositoryProvider).trackComplaint(_trackId);
          if (mounted) setState(() => _tracked = c);
        });
      }),
      const SizedBox(height: 10),
      if (_tracked case final c?) _complaint(c),
      const SizedBox(height: 14),
      Text('MY COMPLAINTS', style: ts(12, w7, context.c.ink)),
      const SizedBox(height: 10),
      ...asyncList(
        ref.watch(complaintsProvider),
        onRetry: () => ref.invalidate(complaintsProvider),
        data: (list) => [
          if (list.isEmpty) Text('No complaints yet.', style: ts(13, w6, context.c.muted)),
          for (final c in list) _complaint(c),
        ],
      ),
    ],
  );
}
