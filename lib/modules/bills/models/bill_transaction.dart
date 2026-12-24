import '../../../core/models/json.dart';

class BillTransaction {
  final String txnRefId, status, biller;
  final int? amountPaise;
  const BillTransaction(
    this.txnRefId,
    this.status,
    this.biller,
    this.amountPaise,
  );

  factory BillTransaction.fromJson(Json j) => BillTransaction(
    asString(j['txnRefId']),
    asString(j['status']),
    asString(j['billerName'] ?? j['biller']),
    asInt(j['payablePaise'] ?? j['amountPaise']),
  );
}
