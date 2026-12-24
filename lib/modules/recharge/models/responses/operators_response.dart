import '../../../../core/models/json.dart';
import '../operator.dart';

class OperatorsResponse {
  final List<Operator> data;
  const OperatorsResponse(this.data);

  factory OperatorsResponse.fromJson(Json json) => OperatorsResponse([
    for (final e in json['data'] as List) Operator.fromJson(asJson(e)),
  ]);
}
