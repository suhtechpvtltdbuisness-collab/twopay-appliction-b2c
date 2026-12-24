import '../../../../core/models/json.dart';
import '../biller.dart';

class BillerResponse {
  final Biller data;
  const BillerResponse(this.data);

  factory BillerResponse.fromJson(Json json) =>
      BillerResponse(Biller.fromJson(asJson(json['data'])));
}
