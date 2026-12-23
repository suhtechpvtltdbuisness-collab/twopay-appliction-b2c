import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/ui.dart';

/// One booking, recharge or bill payment. Opens its ticket or receipt.
class OrderRow extends ConsumerWidget {
  final Order order;
  const OrderRow(this.order, {super.key});

  static TpIcons icon(OrderType type) => switch (type) {
    OrderType.flight => TpIcons.send,
    OrderType.bus => TpIcons.bus,
    OrderType.recharge => TpIcons.phone,
    OrderType.bill => TpIcons.zap,
    OrderType.other => TpIcons.ticket,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final waiting = order.status != 'CONFIRMED';
    return RowCard(
      icon: icon(order.type),
      title: '${order.label} • ${money(order.payablePaise)}',
      subtitle: [
        order.statusLabel,
        if (order.hasRefund) 'Refund ${sentence(order.refundStatus).toLowerCase()}',
        if (order.createdAt != null) longDate(ist(order.createdAt!)),
      ].join(' • '),
      subtitleColor: waiting ? Palette.brown : c.green,
      onTap: () async {
        await Navigator.pushNamed(context, AppRoutes.ticket, arguments: order.id);
        // The order may have been paid or cancelled meanwhile.
        if (context.mounted) ref.invalidate(ordersProvider);
      },
    );
  }
}

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => GreenPage(
    back: false,
    kicker: 'ACTIVITY',
    title: 'History',
    subtitle: 'Your recent activity',
    trailing: TpIcons.clock,
    children: [
      Row(
        children: [
          const Expanded(child: SectionTitle('Recent activity')),
          TextButton(
            onPressed: () => ref.invalidate(ordersProvider),
            child: Text('Refresh', style: ts(12, w6, context.c.green)),
          ),
        ],
      ),
      ...asyncList(
        ref.watch(ordersProvider(allOrders)),
        onRetry: () => ref.invalidate(ordersProvider),
        data: (orders) => [
          if (orders.isEmpty) Text('No transactions yet.', style: ts(13, w4, context.c.mutedGreen)),
          for (final o in orders) OrderRow(o),
        ],
      ),
    ],
  );
}
