import '../../../../core/models/json.dart';
import '../plan.dart';

class PlansResponse {
  final List<Plan> data;
  const PlansResponse(this.data);

  factory PlansResponse.fromJson(Json json) => PlansResponse([
    for (final e in json['data'] as List) Plan.fromJson(asJson(e)),
  ]);
}
