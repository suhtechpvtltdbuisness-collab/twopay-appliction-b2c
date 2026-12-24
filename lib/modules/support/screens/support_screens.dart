import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_strings.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import '../../bills/providers/bills_provider.dart';
import '../models/faq.dart';
import '../providers/support_provider.dart';
import '../../bills/models/complaint.dart';
import '../providers/complaints_provider.dart';
import '../providers/contact_provider.dart';
import '../providers/raise_ticket_provider.dart';
import '../../../utils/ui_actions.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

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
        RowCard(icon: TpIcons.phone, title: 'Call us', subtitle: AppStrings.supportPhone, onTap: () => copyText(AppStrings.supportPhone)),
        RowCard(icon: TpIcons.mail, title: 'Email', subtitle: AppStrings.supportEmail, onTap: () => copyText(AppStrings.supportEmail)),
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
        data: (faqs) => [_FaqList(faqs)],
      ),
      const SizedBox(height: 10),
      TpButton('Back to support', onTap: () => goBack(context)),
    ],
  );
}

/// Questions that drop open to show the answer, one at a time.
class _FaqList extends StatefulWidget {
  final List<Faq> faqs;
  const _FaqList(this.faqs);

  @override
  State<_FaqList> createState() => _FaqListState();
}

class _FaqListState extends State<_FaqList> {
  static const _duration = Duration(milliseconds: 200);
  int? _open;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, f) in widget.faqs.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Semantics(
              button: true,
              expanded: i == _open,
              child: Tap(
                onTap: () => setState(() => _open = i == _open ? null : i),
                color: c.card,
                border: i == _open ? c.teal : c.line,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(f.question, style: ts(15, w6, c.ink, height: 1.35))),
                        const SizedBox(width: 12),
                        // Points down when closed and up when open.
                        AnimatedRotation(
                          turns: i == _open ? -0.25 : 0.25,
                          duration: _duration,
                          child: TpIcon(TpIcons.chevronRight, color: i == _open ? c.teal : c.muted, size: 18),
                        ),
                      ],
                    ),
                    AnimatedSize(
                      duration: _duration,
                      curve: Curves.easeOut,
                      alignment: Alignment.topCenter,
                      child: i == _open
                          ? Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(f.answer, style: ts(13, w4, c.muted, height: 1.5)),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

InputCard _input(BuildContext context, String label, ValueChanged<String> onChanged, {String hint = '', String initial = '', TextInputType keyboard = TextInputType.text, bool mobile = false, Key? key}) => InputCard(
  key: key ?? ValueKey(label),
  label: label,
  hint: hint,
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
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(raiseTicketProvider);
    final form = ref.read(raiseTicketProvider.notifier);
    return NavyPage(
    kicker: 'SUPPORT',
    title: 'Raise a ticket',
    subtitle: 'Tell us what went wrong.',
    children: [
      InfoCard(
        label: 'CATEGORY',
        value: state.category,
        onTap: () async {
          final v = await pickOption(context, 'Select category', ['Flight booking', 'Bus booking', 'Recharge', 'Bill payment']);
          if (v != null) form.setCategory(v);
        },
      ),
      _input(context, 'BOOKING / TRANSACTION ID (OPTIONAL)', (v) => form.reference = v, hint: 'Enter booking or transaction ID'),
      _input(context, 'MESSAGE', (v) => form.message = v, hint: 'Describe your issue'),
      const SizedBox(height: 10),
      TpButton('Submit request', loading: state.loading, onTap: form.submit),
    ],
  );
  }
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
  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(contactProvider);
    final form = ref.read(contactProvider.notifier);
    return NavyPage(
    kicker: 'SUPPORT',
    title: 'Contact us',
    subtitle: 'Send us a message.',
    children: [
      _input(context, 'NAME', (v) => form.name = v, hint: 'Rahul Sharma', keyboard: TextInputType.name),
      _input(context, 'EMAIL', (v) => form.email = v, hint: 'rahul@example.com', keyboard: TextInputType.emailAddress),
      _input(context, 'SUBJECT', (v) => form.subject = v, hint: 'Refund for a cancelled ticket'),
      _input(context, 'MESSAGE', (v) => form.message = v, hint: 'Describe your issue'),
      TpButton('Send message', loading: loading, onTap: form.send),
    ],
  );
  }
}

/// Bharat Connect complaints: find a transaction, raise and track.
class ComplaintsScreen extends ConsumerStatefulWidget {
  final String txnRefId;
  const ComplaintsScreen({super.key, this.txnRefId = ''});

  @override
  ConsumerState<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends ConsumerState<ComplaintsScreen> {
  Widget _complaint(Complaint c) => InfoCard(
    label: c.status.isEmpty ? 'COMPLAINT' : sentence(c.status).toUpperCase(),
    value: c.complaintId,
    note: [c.disposition, if (c.assignedTo.isNotEmpty) 'Assigned to ${c.assignedTo}'].where((e) => e.isNotEmpty).join('\n'),
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(complaintFormProvider(widget.txnRefId));
    final form = ref.read(complaintFormProvider(widget.txnRefId).notifier);
    return NavyPage(
    kicker: 'BHARAT CONNECT',
    title: 'Bill complaints',
    subtitle: 'Raise and track complaints.',
    children: [
      _input(context, 'B-CONNECT TRANSACTION ID', (v) => form.txnRefId = v, hint: 'Enter transaction ID', initial: form.txnRefId, key: ValueKey('txn-${state.picked}')),
      InfoCard(
        label: 'REASON',
        value: state.disposition.isEmpty ? 'Select a reason' : state.disposition,
        placeholder: state.disposition.isEmpty,
        valueSize: 14,
        onTap: form.chooseReason,
      ),
      _input(context, 'DESCRIPTION', (v) => form.description = v, hint: 'Describe the problem'),
      TpButton('Register complaint', loading: state.busy, onTap: form.raise),
      const SizedBox(height: 24),
      _input(context, 'FIND TRANSACTION BY MOBILE', (v) => form.mobile = v, mobile: true),
      if (state.lookup == null)
        TpButton('Send OTP', kind: ButtonKind.mint, onTap: form.sendOtp)
      else ...[
        _input(context, 'OTP', (v) => form.otp = v, hint: 'Enter OTP', initial: form.otp, keyboard: TextInputType.number),
        TpButton('Verify and search', kind: ButtonKind.mint, onTap: form.search),
      ],
      const SizedBox(height: 10),
      if (state.found case final found?) ...[
        if (found.isEmpty) const InfoCard(label: 'SEARCH', value: 'No payments found'),
        for (final t in found)
          InfoCard(
            label: t.biller.isEmpty ? 'TRANSACTION' : t.biller,
            value: t.txnRefId,
            note: [if (t.amountPaise != null) money(t.amountPaise!), if (t.status.isNotEmpty) sentence(t.status), 'Tap to use'].join(' · '),
            onTap: () => form.useTransaction(t.txnRefId),
          ),
      ],
      const SizedBox(height: 24),
      _input(context, 'TRACK BY COMPLAINT ID', (v) => form.trackId = v, hint: 'Enter complaint ID'),
      TpButton('Track', kind: ButtonKind.mint, onTap: form.track),
      const SizedBox(height: 10),
      if (state.tracked case final c?) _complaint(c),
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
}
