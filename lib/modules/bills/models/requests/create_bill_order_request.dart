import '../../../../core/models/json.dart';
import 'bill_params_request.dart';

/// Pay a fetched bill with [quoteId], or directly with the other fields.
class CreateBillOrderRequest {
  final String paymentMode, quoteId, validationId, billerId, planId;
  final Map<String, String> params;
  final int? amountPaise;
  final List<String> amountOptions;
  const CreateBillOrderRequest({
    required this.paymentMode,
    this.quoteId = '',
    this.validationId = '',
    this.billerId = '',
    this.params = const {},
    this.amountPaise,
    this.planId = '',
    this.amountOptions = const [],
  });

  Json toJson() => {
    if (quoteId.isNotEmpty)
      'quoteId': quoteId
    else if (validationId.isNotEmpty)
      'validationId': validationId
    else
      ...BillParamsRequest(billerId, params).toJson(),
    'paymentMode': paymentMode,
    'amountPaise': ?amountPaise,
    if (planId.isNotEmpty) 'planId': planId,
    if (amountOptions.isNotEmpty) 'amountOptions': amountOptions,
  };
}
