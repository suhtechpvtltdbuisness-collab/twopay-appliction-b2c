import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/demo_data.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/ui.dart';
import '../../bottomnav/providers/bottom_nav_provider.dart';

/// Pays the order and records it in history.
Future<void> _pay(WidgetRef ref, PaymentOrder order) async {
  await ref.read(repositoryProvider).pay(order);
  ref.read(historyProvider.notifier).add(
    Activity(
      switch (order.kind) {
        PaymentKind.recharge => ActivityType.recharge,
        PaymentKind.bus => ActivityType.bus,
        PaymentKind.bill => ActivityType.bill,
      },
      '${order.historyTitle} • ${rupees(order.amount)}',
      'Sample • Successful',
      order: order,
    ),
  );
}

void _toTab(BuildContext context, WidgetRef ref, HomeTab tab) {
  ref.read(bottomNavProvider.notifier).select(tab);
  Navigator.popUntil(context, ModalRoute.withName(AppRoutes.home));
}

/// Navy "review before paying" screen for bills, bus and recharge.
class ReviewScreen extends ConsumerStatefulWidget {
  final PaymentOrder order;
  const ReviewScreen({super.key, required this.order});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  bool _loading = false;

  Future<void> _submit() async {
    setState(() => _loading = true);
    await _pay(ref, widget.order);
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.paid, ModalRoute.withName(AppRoutes.home), arguments: widget.order);
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    return NavyPage(
      kicker: o.kicker,
      title: o.title,
      subtitle: o.subtitle,
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
      children: [
        for (final d in o.details) InfoCard(label: d.label, value: d.value, note: d.note),
        InfoCard(label: 'TOTAL PAYABLE', value: rupees(o.amount), note: 'Simulated UPI payment', tinted: true),
        const SizedBox(height: 9),
        TpButton('Simulate payment  ·  ${rupees(o.amount)}', loading: _loading, onTap: _submit),
      ],
    );
  }
}

class PaidScreen extends ConsumerWidget {
  final PaymentOrder order;
  const PaidScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) => NavyPage(
    kicker: 'DEMO RECEIPT',
    title: order.doneTitle,
    subtitle: 'No money was charged.',
    padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
    children: [
      InfoCard(label: '✓  DEMO PAYMENT COMPLETE', value: rupees(order.amount), note: order.reference, tinted: true),
      const SizedBox(height: 2),
      InfoCard(label: order.doneLabel, value: order.doneValue, note: order.doneNote),
      const SizedBox(height: 21),
      TpButton('View history', onTap: () => _toTab(context, ref, HomeTab.history)),
      const SizedBox(height: 12),
      TpButton('Back to home', kind: ButtonKind.mint, onTap: () => _toTab(context, ref, HomeTab.home)),
    ],
  );
}

/// White payment-method screen (₹299 recharge).
class PaymentMethodsScreen extends ConsumerStatefulWidget {
  final PaymentOrder order;
  const PaymentMethodsScreen({super.key, required this.order});

  @override
  ConsumerState<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends ConsumerState<PaymentMethodsScreen> {
  int _method = 0;
  bool _loading = false;

  static const _methods = [
    (TpIcons.zap, 'UPI', 'Pay with any UPI app'),
    (TpIcons.card, 'Debit or credit card', 'Via payment gateway'),
    (TpIcons.bank, 'Net banking', 'All major banks'),
    (TpIcons.wallet, 'TwoPay Wallet', 'Balance ₹6,000'),
  ];

  Future<void> _submit() async {
    setState(() => _loading = true);
    await _pay(ref, widget.order);
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.success, ModalRoute.withName(AppRoutes.home), arguments: widget.order);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final o = widget.order;
    final operator = o.doneNote.split(' ').first;
    return GreenPage(
      kicker: 'CHECKOUT',
      title: 'Payment',
      subtitle: '$operator recharge · ${rupees(o.amount)}',
      trailing: TpIcons.lock,
      progress: 0.31,
      children: [
        const SectionTitle('Choose a payment method'),
        for (final (i, m) in _methods.indexed)
          RowCard(
            icon: m.$1,
            title: m.$2,
            subtitle: m.$3,
            selected: i == _method,
            trailing: Container(
              width: 15,
              height: 15,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: i == _method ? c.green : c.mutedGreen, width: 1.5)),
              child: i == _method ? DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: c.green)) : null,
            ),
            onTap: () => setState(() => _method = i),
          ),
        TpButton('Pay ${rupees(o.amount)}', kind: ButtonKind.green, loading: _loading, onTap: _submit),
      ],
    );
  }
}

class SuccessScreen extends ConsumerWidget {
  final PaymentOrder order;
  const SuccessScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    return GreenPage(
      back: false,
      kicker: 'TRANSACTION',
      title: 'Payment successful',
      subtitle: 'Your recharge payment went through',
      trailing: TpIcons.check,
      children: [
        Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c.greenSoft),
            child: Center(child: TpIcon(TpIcons.check, color: c.green, size: 46)),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(16, 17, 16, 15),
          decoration: BoxDecoration(color: c.card, border: Border.all(color: c.greenLine), borderRadius: BorderRadius.circular(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${rupees(order.amount)} paid', style: ts(22, w7, c.inkGreen)),
              const SizedBox(height: 4),
              Text('Mobile recharge • Sample receipt', style: ts(12, w4, c.mutedGreen)),
            ],
          ),
        ),
        TpButton('Download receipt', kind: ButtonKind.green, onTap: () => Navigator.pushNamed(context, AppRoutes.receipt, arguments: order)),
        const SizedBox(height: 12),
        Tap(
          onTap: () => _toTab(context, ref, HomeTab.home),
          color: c.card,
          border: c.greenLine,
          padding: const EdgeInsets.all(16),
          child: Text('Back to Home', style: ts(15, w6, c.green)),
        ),
      ],
    );
  }
}

class ReceiptScreen extends ConsumerWidget {
  final PaymentOrder order;
  const ReceiptScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (order.kind != PaymentKind.recharge) return PaidScreen(order: order);
    final plan = rechargePlans.firstWhere((p) => p.reference == order.reference);
    final operator = order.doneNote;
    return NavyPage(
      kicker: 'DEMO RECEIPT',
      title: 'Recharge receipt',
      subtitle: '$operator · ${longDate(departureDate)}',
      padding: const EdgeInsets.fromLTRB(24, 25, 24, 24),
      children: [
        InfoCard(label: 'AMOUNT PAID', value: rupees(order.amount), note: 'Reference ${order.reference} · Simulated UPI'),
        InfoCard(label: 'PLAN', value: plan.data, note: '${order.doneValue} · $operator'),
        const SizedBox(height: 28),
        TpButton('View history', onTap: () => _toTab(context, ref, HomeTab.history)),
      ],
    );
  }
}
