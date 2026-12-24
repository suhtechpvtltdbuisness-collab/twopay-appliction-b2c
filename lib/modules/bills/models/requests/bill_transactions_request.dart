import '../../../../core/models/json.dart';

/// Search by [txnRefId], or by mobile and dates with a [lookupToken].
class BillTransactionsRequest {
  final String txnRefId, mobile, from, to, lookupToken;
  const BillTransactionsRequest({
    this.txnRefId = '',
    this.mobile = '',
    this.from = '',
    this.to = '',
    this.lookupToken = '',
  });

  Json toJson() => {
    if (txnRefId.isNotEmpty) 'txnRefId': txnRefId,
    if (mobile.isNotEmpty) 'mobile': mobile,
    if (from.isNotEmpty) 'from': from,
    if (to.isNotEmpty) 'to': to,
    if (lookupToken.isNotEmpty) 'lookupToken': lookupToken,
  };
}
