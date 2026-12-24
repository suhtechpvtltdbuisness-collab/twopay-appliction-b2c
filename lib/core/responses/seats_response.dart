import '../models/json.dart';
import '../models/seat.dart';

class SeatsResponse {
  final List<Seat> data;
  const SeatsResponse(this.data);

  factory SeatsResponse.fromJson(Json json) => SeatsResponse([
    for (final e in json['data'] as List) Seat.fromJson(asJson(e)),
  ]);
}
