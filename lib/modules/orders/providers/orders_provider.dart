import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/orders_repository.dart';
import '../../../core/models/offer.dart';
import '../models/order.dart';
import '../models/requests/orders_request.dart';
import '../../../roots/routes.dart';
import '../../../utils/ui_actions.dart';

/// All orders, or one `FLIGHT`/`BUS`/`RECHARGE`/`BILL` type and journey view.
final ordersProvider = FutureProvider.autoDispose.family<List<Order>, ({String type, String view})>(
  (ref, f) async => (await ref.watch(ordersRepositoryProvider).orders(OrdersRequest(type: f.type, view: f.view))).data,
);
const allOrders = (type: '', view: '');

final orderProvider = FutureProvider.autoDispose.family<Order, String>(
  (ref, id) async => (await ref.watch(ordersRepositoryProvider).order(id)).data,
);

final orderOffersProvider = FutureProvider.autoDispose.family<List<Offer>, String>(
  (ref, id) async => (await ref.watch(ordersRepositoryProvider).orderOffers(id)).data,
);

/// Opens an order's ticket and reloads the lists afterwards, as it may have
/// been paid or cancelled meanwhile.
final openOrderProvider = Provider<Future<void> Function(String id)>(
  (ref) => (id) async {
    await appNavigator.pushNamed(AppRoutes.ticket, arguments: id);
    ref.invalidate(ordersProvider);
  },
);
