import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../orders/models/order.dart';
import '../../orders/models/requests/apply_offer_request.dart';
import '../../orders/providers/orders_provider.dart';
import '../../orders/repository/orders_repository.dart';
import '../screens/payment_screens.dart';
import '../../../roots/routes.dart';
import '../../../utils/ui_actions.dart';

typedef ReviewState = ({bool loading, bool noGateway});

/// Applies a coupon to an order and pays it.
class ReviewNotifier extends Notifier<ReviewState> {
  ReviewNotifier(this.orderId);
  final String orderId;

  @override
  ReviewState build() => (loading: false, noGateway: false);

  Future<void> _run(Future<void> Function() action) async {
    state = (loading: true, noGateway: state.noGateway);
    await guard(ref, action);
    if (ref.mounted) state = (loading: false, noGateway: state.noGateway);
  }

  Future<void> _changeOffer(Future<void> Function() action) => _run(() async {
    await action();
    if (!ref.mounted) return;
    ref.invalidate(orderProvider(orderId));
    ref.invalidate(orderOffersProvider(orderId));
  });

  Future<void> applyOffer(String code) => _changeOffer(
    () => ref.read(ordersRepositoryProvider).applyOffer(orderId, ApplyOfferRequest(code)),
  );

  Future<void> removeOffer() => _changeOffer(() => ref.read(ordersRepositoryProvider).removeOffer(orderId));

  /// Reads the order back and moves on only when the server says it is paid.
  Future<void> _finish() async {
    final order = (await ref.read(ordersRepositoryProvider).order(orderId)).data;
    if (!ref.mounted) return;
    ref.invalidate(orderProvider(orderId));
    ref.invalidate(ordersProvider);
    switch (order.status) {
      case 'PENDING_PAYMENT':
        toast('The payment was not completed. You can try again.');
      case 'CONFIRMED' || 'PROCESSING':
        final route = switch (order.type) {
          OrderType.flight => AppRoutes.confirmed,
          OrderType.recharge => AppRoutes.success,
          _ => AppRoutes.paid,
        };
        appNavigator.pushReplacementNamed(route, arguments: order.id);
      default:
        appNavigator.pushReplacementNamed(AppRoutes.ticket, arguments: order.id);
    }
  }

  Future<void> pay() => _run(() async {
    final form = await ref.read(ordersRepositoryProvider).pay(orderId);
    if (!ref.mounted) return;
    if (form == null) {
      state = (loading: state.loading, noGateway: true);
      return;
    }
    if (kIsWeb || WebViewPlatform.instance == null) {
      return toast('Online payment is available in the Android and iOS app.');
    }
    await appNavigator.push(
      MaterialPageRoute<void>(builder: (_) => GatewayScreen(action: form.action, fields: form.fields)),
    );
    if (ref.mounted) await _finish();
  });

  Future<void> completeTestPayment() => _run(() async {
    await ref.read(ordersRepositoryProvider).testConfirm(orderId);
    if (ref.mounted) await _finish();
  });
}

final reviewProvider = NotifierProvider.autoDispose.family<ReviewNotifier, ReviewState, String>(ReviewNotifier.new);
