import 'biller.dart';

/// A bill payment ready for the customer to pick a payment mode. It is paid
/// from a fetched [quoteId], a [validationId], or the biller's [params].
class BillDraft {
  final Biller biller;
  final String quoteId, validationId, planId;
  final Map<String, String> params;

  /// The bill amount shown to the customer.
  final int payPaise, feePaise;

  /// The amount to send, only when the customer chose it.
  final int? amountPaise;
  final List<String> amountOptions;

  const BillDraft({
    required this.biller,
    required this.payPaise,
    this.feePaise = 0,
    this.quoteId = '',
    this.validationId = '',
    this.planId = '',
    this.params = const {},
    this.amountPaise,
    this.amountOptions = const [],
  });
}
