import '../../../../core/models/json.dart';
import '../biller_plan.dart';

class BillerPlansResponse {
  final List<BillerPlan> data;
  const BillerPlansResponse(this.data);

  factory BillerPlansResponse.fromJson(Json json) => BillerPlansResponse([
    for (final e in json['data'] as List) BillerPlan.fromJson(asJson(e)),
  ]);
}
