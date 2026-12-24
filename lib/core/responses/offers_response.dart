import '../models/json.dart';
import '../models/offer.dart';

class OffersResponse {
  final List<Offer> data;
  const OffersResponse(this.data);

  factory OffersResponse.fromJson(Json json) => OffersResponse([
    for (final e in json['data'] as List) Offer.fromJson(asJson(e)),
  ]);
}
