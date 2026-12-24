import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../bills/repository/bills_repository.dart';
import '../models/cancellation.dart';
import '../models/order.dart';
import 'orders_provider.dart';
import '../repository/orders_repository.dart';
import '../../../utils/ui_actions.dart';

typedef OrderActionsState = ({Cancellation? cancellation, bool busy});

/// Paying, checking and cancelling one order from its ticket.
class OrderActionsNotifier extends Notifier<OrderActionsState> {
  OrderActionsNotifier(this.orderId);
  final String orderId;

  @override
  OrderActionsState build() => (cancellation: null, busy: false);

  void reload() {
    ref.invalidate(orderProvider(orderId));
    ref.invalidate(ordersProvider);
  }

  Future<void> open(String route, Object args) async {
    await appNavigator.pushNamed(route, arguments: args);
    if (ref.mounted) reload();
  }

  Future<void> _run(Future<void> Function() action) async {
    state = (cancellation: state.cancellation, busy: true);
    await guard(ref, action);
    if (ref.mounted) state = (cancellation: state.cancellation, busy: false);
  }

  Future<void> checkStatus(Order order) => _run(() async {
    if (order.type == OrderType.bill) await ref.read(billsRepositoryProvider).checkBillStatus(order.id);
    if (ref.mounted) reload();
  });

  Future<void> askCancellation() => _run(() async {
    final quote = (await ref.read(ordersRepositoryProvider).cancellation(orderId)).data;
    if (ref.mounted) state = (cancellation: quote, busy: state.busy);
  });

  Future<void> confirmCancellation() => _run(() async {
    await ref.read(ordersRepositoryProvider).cancel(orderId);
    if (!ref.mounted) return;
    keepBooking();
    toast('Booking cancelled. The refund stays pending until it is processed.');
    reload();
  });

  void keepBooking() => state = (cancellation: null, busy: state.busy);
}

final orderActionsProvider = NotifierProvider.autoDispose.family<OrderActionsNotifier, OrderActionsState, String>(
  OrderActionsNotifier.new,
);
