import '../../../../core/models/json.dart';
import '../biller_summary.dart';

class BillersResponse {
  final List<BillerSummary> data;
  const BillersResponse(this.data);

  factory BillersResponse.fromJson(Json json) => BillersResponse([
    for (final e in json['data'] as List) BillerSummary.fromJson(asJson(e)),
  ]);
}
