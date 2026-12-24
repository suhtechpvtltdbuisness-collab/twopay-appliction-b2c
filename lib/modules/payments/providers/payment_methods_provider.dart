import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../bills/models/bill_draft.dart';
import '../../bills/models/requests/create_bill_order_request.dart';
import '../../bills/repository/bills_repository.dart';
import '../../../roots/routes.dart';
import '../../../utils/ui_actions.dart';

/// The state is true while the bill order is being created.
class PaymentMethodsNotifier extends Notifier<bool> {
  PaymentMethodsNotifier(this.draft);
  final BillDraft draft;

  @override
  bool build() => false;

  Future<void> submit(String mode) async {
    state = true;
    await guard(ref, () async {
      final id = (await ref.read(billsRepositoryProvider).createBillOrder(
        CreateBillOrderRequest(
          paymentMode: mode,
          quoteId: draft.quoteId,
          validationId: draft.validationId,
          billerId: draft.biller.id,
          params: draft.params,
          amountPaise: draft.amountPaise,
          planId: draft.planId,
          amountOptions: draft.amountOptions,
        ),
      )).orderId;
      if (ref.mounted) appNavigator.pushReplacementNamed(AppRoutes.review, arguments: id);
    });
    if (ref.mounted) state = false;
  }
}

final paymentMethodsProvider = NotifierProvider.autoDispose.family<PaymentMethodsNotifier, bool, BillDraft>(
  PaymentMethodsNotifier.new,
);
