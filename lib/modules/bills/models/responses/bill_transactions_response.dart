import '../../../../core/models/json.dart';
import '../bill_transaction.dart';

class BillTransactionsResponse {
  final List<BillTransaction> data;
  const BillTransactionsResponse(this.data);

  factory BillTransactionsResponse.fromJson(Json json) =>
      BillTransactionsResponse([
        for (final e in json['data'] as List)
          BillTransaction.fromJson(asJson(e)),
      ]);
}
