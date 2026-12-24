import '../../../../core/models/json.dart';
import '../flight_offer.dart';

class FareResponse {
  final FlightOffer data;
  const FareResponse(this.data);

  factory FareResponse.fromJson(Json json) =>
      FareResponse(FlightOffer.fromJson(asJson(json['data'])));
}
