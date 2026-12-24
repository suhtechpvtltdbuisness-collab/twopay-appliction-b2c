import '../../../../core/models/json.dart';
import '../cancellation.dart';

class CancellationResponse {
  final Cancellation data;
  const CancellationResponse(this.data);

  factory CancellationResponse.fromJson(Json json) =>
      CancellationResponse(Cancellation.fromJson(asJson(json['data'])));
}
