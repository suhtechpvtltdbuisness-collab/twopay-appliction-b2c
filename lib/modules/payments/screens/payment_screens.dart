import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/ui.dart';
import '../../bottomnav/providers/bottom_nav_provider.dart';

void _toTab(BuildContext context, WidgetRef ref, HomeTab tab) {
  ref.invalidate(ordersProvider);
  ref.read(bottomNavProvider.notifier).select(tab);
  Navigator.popUntil(context, ModalRoute.withName(AppRoutes.home));
}

/// A page that posts the gateway form as soon as it loads.
String gatewayFormHtml(String action, Map<String, String> fields) {
  const escape = HtmlEscape(HtmlEscapeMode.attribute);
  final inputs = [
    for (final MapEntry(:key, :value) in fields.entries)
      '<input type="hidden" name="${escape.convert(key)}" value="${escape.convert(value)}">',
  ].join();
  return '<!DOCTYPE html><html><body onload="document.forms[0].submit()">'
      '<form method="post" action="${escape.convert(action)}">$inputs</form></body></html>';
}

/// Shows the payment gateway until it sends the customer back.
class GatewayScreen extends StatefulWidget {
  final String action;
  final Map<String, String> fields;
  const GatewayScreen({super.key, required this.action, required this.fields});

  @override
  State<GatewayScreen> createState() => _GatewayScreenState();
}

class _GatewayScreenState extends State<GatewayScreen> {
  late final _web = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setNavigationDelegate(NavigationDelegate(
      onNavigationRequest: (request) {
        // The return address carries ?payment=success|failed|refund. The
        // result itself is always read back from the API.
        if (Uri.tryParse(request.url)?.queryParameters.containsKey('payment') == true) {
          Navigator.pop(context);
          return NavigationDecision.prevent;
        }
        return NavigationDecision.navigate;
      },
    ))
    ..loadHtmlString(gatewayFormHtml(widget.action, widget.fields));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Secure payment')),
    body: WebViewWidget(controller: _web),
  );
}

/// Review an order, apply a coupon and pay it.
class ReviewScreen extends ConsumerStatefulWidget {
  final String orderId;
  const ReviewScreen({super.key, required this.orderId});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  bool _loading = false;
  bool _noGateway = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _loading = true);
    await attempt(context, action);
    if (mounted) setState(() => _loading = false);
  }

  /// Reads the order back and moves on only when the server says it is paid.
  Future<void> _finish() async {
    final order = await ref.read(repositoryProvider).order(widget.orderId);
    if (!mounted) return;
    ref.invalidate(orderProvider(widget.orderId));
    ref.invalidate(ordersProvider);
    switch (order.status) {
      case 'PENDING_PAYMENT':
        showMessage(context, 'The payment was not completed. You can try again.');
      case 'CONFIRMED' || 'PROCESSING':
        final route = switch (order.type) {
          OrderType.flight => AppRoutes.confirmed,
          OrderType.recharge => AppRoutes.success,
          _ => AppRoutes.paid,
        };
        Navigator.pushReplacementNamed(context, route, arguments: order.id);
      default:
        Navigator.pushReplacementNamed(context, AppRoutes.ticket, arguments: order.id);
    }
  }

  Future<void> _pay() => _run(() async {
    final form = await ref.read(repositoryProvider).pay(widget.orderId);
    if (!mounted) return;
    if (form == null) return setState(() => _noGateway = true);
    if (kIsWeb || WebViewPlatform.instance == null) {
      return showMessage(context, 'Online payment is available in the Android and iOS app.');
    }
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => GatewayScreen(action: form.action, fields: form.fields)),
    );
    await _finish();
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final value = ref.watch(orderProvider(widget.orderId));
    final order = value.value;
    final repository = ref.read(repositoryProvider);

    Future<void> change(Future<void> Function() action) => _run(() async {
      await action();
      ref.invalidate(orderProvider(widget.orderId));
      ref.invalidate(orderOffersProvider(widget.orderId));
    });

    return NavyPage(
      kicker: 'CHECKOUT',
      title: order?.label ?? 'Review',
      subtitle: 'Check the details before you pay.',
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
      children: [
        ...asyncList(
          value,
          onRetry: () => ref.invalidate(orderProvider(widget.orderId)),
          data: (o) => [
            for (final row in o.summary) InfoCard(label: row.label, value: row.value),
            InfoCard(
              label: 'TOTAL PAYABLE',
              value: money(o.payablePaise),
              note: o.discountPaise > 0 ? 'Coupon ${o.offerCode} · saved ${money(o.discountPaise)}' : '',
              tinted: true,
            ),
            if (!o.canPay)
              InfoCard(label: 'STATUS', value: o.statusLabel, note: o.isExpired ? 'Not paid in time. Please book again.' : '')
            else ...[
              if (o.offerCode.isNotEmpty)
                TpButton('Remove coupon ${o.offerCode}', kind: ButtonKind.mint, onTap: () => change(() => repository.removeOffer(o.id)))
              else
                for (final offer in ref.watch(orderOffersProvider(o.id)).value ?? const <Offer>[])
                  InfoCard(
                    label: offer.applicable ? 'TAP TO APPLY ${offer.code}' : 'LOCKED · ${offer.code}',
                    value: offer.title,
                    note: offer.applicable && offer.discountPaise != null ? 'You save ${money(offer.discountPaise!)}' : '',
                    onTap: offer.applicable ? () => change(() => repository.applyOffer(o.id, offer.code)) : null,
                  ),
              const SizedBox(height: 9),
              TpButton('Pay ${money(o.payablePaise)}', loading: _loading, onTap: _pay),
              if (_noGateway) ...[
                const SizedBox(height: 12),
                Text('Online payment is not set up on the server yet. No money has been charged.', style: ts(13, w6, c.muted)),
                if (o.isMock) ...[
                  const SizedBox(height: 12),
                  TpButton('Complete as test payment', kind: ButtonKind.mint, onTap: () => _run(() async {
                    await repository.testConfirm(o.id);
                    await _finish();
                  })),
                ],
              ],
            ],
          ],
        ),
      ],
    );
  }
}

class PaidScreen extends ConsumerWidget {
  final String orderId;
  const PaidScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(orderProvider(orderId));
    final order = value.value;
    return NavyPage(
      back: false,
      kicker: 'RECEIPT',
      title: order?.status == 'CONFIRMED' ? '${order!.label} confirmed' : 'Payment processing',
      subtitle: order?.status == 'CONFIRMED' ? 'Your payment went through.' : 'This can take a few minutes.',
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
      children: [
        ...asyncList(
          value,
          onRetry: () => ref.invalidate(orderProvider(orderId)),
          data: (o) => [
            InfoCard(label: o.statusLabel.toUpperCase(), value: money(o.payablePaise), note: o.providerReference, tinted: true),
            const SizedBox(height: 21),
            TpButton('View receipt', onTap: () => Navigator.pushNamed(context, AppRoutes.receipt, arguments: o.id)),
          ],
        ),
        const SizedBox(height: 12),
        TpButton('View history', onTap: () => _toTab(context, ref, HomeTab.history)),
        const SizedBox(height: 12),
        TpButton('Back to home', kind: ButtonKind.mint, onTap: () => _toTab(context, ref, HomeTab.home)),
      ],
    );
  }
}

/// White payment-mode screen. The modes are those the biller accepts.
class PaymentMethodsScreen extends ConsumerStatefulWidget {
  final BillDraft draft;
  const PaymentMethodsScreen({super.key, required this.draft});

  @override
  ConsumerState<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends ConsumerState<PaymentMethodsScreen> {
  int _method = 0;
  bool _loading = false;

  static TpIcons _icon(String mode) => switch (mode) {
    'UPI' => TpIcons.zap,
    'Internet Banking' => TpIcons.bank,
    'Wallet' => TpIcons.wallet,
    _ => TpIcons.card,
  };

  Future<void> _submit(String mode) async {
    final d = widget.draft;
    setState(() => _loading = true);
    await attempt(context, () async {
      final id = await ref.read(repositoryProvider).createBillOrder(
        paymentMode: mode,
        quoteId: d.quoteId,
        validationId: d.validationId,
        billerId: d.biller.id,
        params: d.params,
        amountPaise: d.amountPaise,
        planId: d.planId,
        amountOptions: d.amountOptions,
      );
      if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.review, arguments: id);
    });
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final d = widget.draft;
    final modes = [for (final m in d.biller.paymentModes) if (m.allows(d.payPaise)) m.name];
    return GreenPage(
      kicker: 'CHECKOUT',
      title: 'Payment',
      subtitle: '${d.biller.name} · ${money(d.payPaise)}',
      trailing: TpIcons.lock,
      progress: 0.31,
      children: [
        const SectionTitle('Choose a payment method'),
        if (modes.isEmpty) Text('This biller accepts no payment method for this amount.', style: ts(13, w4, c.mutedGreen)),
        for (final (i, m) in modes.indexed)
          RowCard(
            icon: _icon(m),
            title: m,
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
        if (d.feePaise > 0) Text('Convenience fee (CCF) ${money(d.feePaise)} is added.', style: ts(12, w4, c.mutedGreen)),
        const SizedBox(height: 12),
        TpButton(
          'Continue · ${money(d.payPaise + d.feePaise)}',
          kind: ButtonKind.green,
          loading: _loading,
          onTap: modes.isEmpty ? null : () => _submit(modes[_method]),
        ),
      ],
    );
  }
}

class SuccessScreen extends ConsumerWidget {
  final String orderId;
  const SuccessScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final value = ref.watch(orderProvider(orderId));
    final done = value.value?.status == 'CONFIRMED';
    return GreenPage(
      back: false,
      kicker: 'TRANSACTION',
      title: done ? 'Payment successful' : 'Payment processing',
      subtitle: done ? 'Your recharge payment went through' : 'This can take a few minutes',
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
        ...asyncList(
          value,
          onRetry: () => ref.invalidate(orderProvider(orderId)),
          data: (order) => [
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.fromLTRB(16, 17, 16, 15),
              decoration: BoxDecoration(color: c.card, border: Border.all(color: c.greenLine), borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${money(order.payablePaise)} paid', style: ts(22, w7, c.inkGreen)),
                  const SizedBox(height: 4),
                  Text('${order.label} • ${order.statusLabel}', style: ts(12, w4, c.mutedGreen)),
                ],
              ),
            ),
            TpButton('View receipt', kind: ButtonKind.green, onTap: () => Navigator.pushNamed(context, AppRoutes.receipt, arguments: order.id)),
          ],
        ),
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
