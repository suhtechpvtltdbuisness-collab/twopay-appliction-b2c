import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/ui.dart';
import '../../history/screens/history_screen.dart';

class ConfirmedScreen extends ConsumerWidget {
  final String orderId;
  const ConfirmedScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final value = ref.watch(orderProvider(orderId));
    final confirmed = value.value?.status == 'CONFIRMED';
    return NavyPage(
      back: false,
      kicker: 'BOOKING  /  ${confirmed ? 'CONFIRMED' : 'PROCESSING'}',
      title: confirmed ? 'You’re ready to fly' : 'Almost there',
      subtitle: confirmed ? 'Your booking is confirmed.' : 'The airline is processing your booking.',
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 24),
      children: [
        ...asyncList(
          value,
          onRetry: () => ref.invalidate(orderProvider(orderId)),
          data: (order) => [
            Container(
              padding: const EdgeInsets.fromLTRB(17, 15, 17, 14),
              decoration: BoxDecoration(color: c.mint, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('✓  ${order.statusLabel.toUpperCase()}', style: ts(12, w7, c.teal)),
                  const SizedBox(height: 13),
                  Text(order.providerReference.isEmpty ? 'PNR pending' : order.providerReference, style: ts(32, w7, c.ink)),
                  const SizedBox(height: 7),
                  Text('TwoPay booking reference', style: ts(11.5, w6, c.muted)),
                ],
              ),
            ),
            const SizedBox(height: 33),
            TpButton('View e-ticket', arrow: true, onTap: () => Navigator.pushNamed(context, AppRoutes.ticket, arguments: order.id)),
          ],
        ),
        const SizedBox(height: 12),
        TpButton('View bookings', kind: ButtonKind.mint, onTap: () => Navigator.pushNamed(context, AppRoutes.bookings)),
        const SizedBox(height: 12),
        TpButton('Done', kind: ButtonKind.mint, onTap: () => goBack(context)),
      ],
    );
  }
}

/// The ticket or receipt of any order, with payment and cancellation.
class TicketScreen extends ConsumerStatefulWidget {
  final String orderId;
  const TicketScreen({super.key, required this.orderId});

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  Cancellation? _cancellation;
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    await attempt(context, action);
    if (mounted) setState(() => _busy = false);
  }

  void _reload() {
    ref.invalidate(orderProvider(widget.orderId));
    ref.invalidate(ordersProvider);
  }

  Future<void> _open(String route, Object args) async {
    await Navigator.pushNamed(context, route, arguments: args);
    if (mounted) _reload();
  }

  List<Widget> _actions(Order order) {
    final repository = ref.read(repositoryProvider);
    return [
      if (order.canPay) TpButton('Pay ${money(order.payablePaise)}', onTap: () => _open(AppRoutes.review, order.id)),
      if (order.status == 'PROCESSING') ...[
        TpButton('Check status', loading: _busy, onTap: () => _run(() async {
          if (order.type == OrderType.bill) await repository.checkBillStatus(order.id);
          _reload();
        })),
        const SizedBox(height: 12),
      ],
      if (order.type == OrderType.bill && order.providerReference.isNotEmpty)
        TpButton('Raise a complaint', kind: ButtonKind.mint, onTap: () => _open(AppRoutes.complaints, order.providerReference)),
      if (order.isJourney && order.status == 'CONFIRMED')
        if (_cancellation case final quote?) ...[
          InfoCard(
            label: 'CANCELLATION',
            value: quote.refundPaise == null ? 'Cancel this booking?' : 'Refund ${money(quote.refundPaise!)}',
            note: quote.chargePaise == null ? '' : 'Cancellation charge ${money(quote.chargePaise!)}',
          ),
          TpButton('Confirm cancellation', loading: _busy, onTap: () => _run(() async {
            await repository.cancel(order.id);
            if (!mounted) return;
            setState(() => _cancellation = null);
            showMessage(context, 'Booking cancelled. The refund stays pending until it is processed.');
            _reload();
          })),
          const SizedBox(height: 12),
          TpButton('Keep my booking', kind: ButtonKind.mint, onTap: () => setState(() => _cancellation = null)),
        ] else
          TpButton('Cancel booking', kind: ButtonKind.mint, loading: _busy, onTap: () => _run(() async {
            final quote = await repository.cancellation(order.id);
            if (mounted) setState(() => _cancellation = quote);
          })),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final value = ref.watch(orderProvider(widget.orderId));
    final order = value.value;
    return NavyPage(
      kicker: 'TWOPAY  /  ${order?.isJourney == true ? 'E-TICKET' : 'RECEIPT'}',
      title: order?.label ?? 'Order details',
      subtitle: order == null ? '' : order.statusLabel,
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 20),
      children: [
        ...asyncList(
          value,
          onRetry: _reload,
          data: (o) => [
            Container(
              padding: const EdgeInsets.fromLTRB(15, 14, 15, 20),
              decoration: BoxDecoration(color: c.card, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(18)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(o.providerReference.isEmpty ? 'ORDER ID' : 'REFERENCE', style: ts(10, w7, c.teal)),
                  const SizedBox(height: 5),
                  SelectableText(o.providerReference.isEmpty ? o.id : o.providerReference, style: ts(o.providerReference.isEmpty ? 16 : 26, w7, c.ink)),
                  const SizedBox(height: 14),
                  for (final row in o.summary)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(row.label, style: ts(10, w7, c.teal)),
                          const SizedBox(height: 3),
                          Text(row.value, style: ts(14, w7, c.ink)),
                        ],
                      ),
                    ),
                  Divider(height: 8, color: c.line),
                  const SizedBox(height: 12),
                  if (o.createdAt != null) Text('Booked on ${longDate(ist(o.createdAt!))}', style: ts(12, w6, c.muted)),
                  if (o.discountPaise > 0) Text('Coupon ${o.offerCode} · saved ${money(o.discountPaise)}', style: ts(12, w6, c.muted)),
                  if (o.hasRefund) Text('Refund: ${sentence(o.refundStatus)}', style: ts(12, w7, Palette.brown)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: Text(o.status == 'PENDING_PAYMENT' ? 'Amount payable' : 'Amount', style: ts(15, w7, c.muted))),
                      Text(money(o.payablePaise), style: ts(23, w7, c.teal)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ..._actions(o),
          ],
        ),
      ],
    );
  }
}

class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  static const _views = [('', 'All'), ('upcoming', 'Upcoming'), ('completed', 'Completed'), ('cancelled', 'Cancelled')];
  String _view = '';

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final filter = (type: '', view: _view);
    return NavyPage(
      kicker: 'TWOPAY  /  TRIPS',
      title: 'Bookings',
      subtitle: 'Your flights and buses.',
      padding: const EdgeInsets.fromLTRB(24, 23, 24, 24),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (view, label) in _views)
              Tap(
                onTap: () => setState(() => _view = view),
                color: view == _view ? c.navy : c.card,
                border: c.line,
                radius: 10,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text(label, style: ts(12, w7, view == _view ? Colors.white : c.muted)),
              ),
          ],
        ),
        const SizedBox(height: 15),
        ...asyncList(
          ref.watch(ordersProvider(filter)),
          onRetry: () => ref.invalidate(ordersProvider(filter)),
          data: (orders) {
            final trips = orders.where((o) => o.isJourney);
            return [
              if (trips.isEmpty) Text('No bookings here yet.', style: ts(13, w6, c.muted)),
              for (final o in trips) OrderRow(o),
            ];
          },
        ),
        const SizedBox(height: 20),
        TpButton('Search flights', arrow: true, onTap: () => Navigator.pushNamed(context, AppRoutes.flights)),
        const SizedBox(height: 14),
        TpButton('Search buses', kind: ButtonKind.mint, onTap: () => Navigator.pushNamed(context, AppRoutes.buses)),
      ],
    );
  }
}
