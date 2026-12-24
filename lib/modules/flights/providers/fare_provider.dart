import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'flights_provider.dart';
import '../../../utils/ui_actions.dart';

class FareNotifier extends Notifier<void> {
  /// The coupon code being typed.
  String code = '';

  @override
  void build() {}

  Future<void> toggleCoupon() async {
    hideKeyboard();
    final flights = ref.read(flightsProvider.notifier);
    if (ref.read(flightsProvider).offerCode.isNotEmpty) return flights.removeOffer();
    if (code.isEmpty) return toast('Enter a coupon code');
    await guard(ref, () => flights.applyOffer(code));
  }
}

final fareProvider = NotifierProvider.autoDispose<FareNotifier, void>(FareNotifier.new);
