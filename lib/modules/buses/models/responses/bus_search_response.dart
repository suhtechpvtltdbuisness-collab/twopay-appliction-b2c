import '../../../../core/models/json.dart';
import '../bus_offer.dart';

class BusSearchResponse {
  final List<BusOffer> data;
  const BusSearchResponse(this.data);

  factory BusSearchResponse.fromJson(Json json) => BusSearchResponse([
    for (final e in json['data'] as List) BusOffer.fromJson(asJson(e)),
  ]);
}
