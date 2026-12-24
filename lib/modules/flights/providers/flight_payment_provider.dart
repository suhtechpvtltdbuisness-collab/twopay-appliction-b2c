import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'flights_provider.dart';
import '../../orders/providers/orders_provider.dart';
import '../../../roots/routes.dart';
import '../../../utils/ui_actions.dart';

/// The state is true while the booking is being created.
class FlightPaymentNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> pay(String orderId) async {
    await appNavigator.pushNamed(AppRoutes.review, arguments: orderId);
    if (ref.mounted) ref.invalidate(orderProvider(orderId));
  }

  Future<void> book() async {
    state = true;
    final ok = await guard(ref, () => ref.read(flightsProvider.notifier).book());
    if (!ref.mounted) return;
    state = false;
    final legs = ref.read(flightsProvider).legs;
    if (ok && legs.length == 1) await pay(legs.first.orderId);
  }
}

final flightPaymentProvider = NotifierProvider.autoDispose<FlightPaymentNotifier, bool>(FlightPaymentNotifier.new);
