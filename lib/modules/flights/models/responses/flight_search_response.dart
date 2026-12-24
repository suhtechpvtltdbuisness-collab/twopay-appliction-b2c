import '../../../../core/models/json.dart';
import '../flight_offer.dart';

class FlightSearchResponse {
  final List<FlightOffer> data;
  const FlightSearchResponse(this.data);

  factory FlightSearchResponse.fromJson(Json json) => FlightSearchResponse([
    for (final e in json['data'] as List) FlightOffer.fromJson(asJson(e)),
  ]);
}
