import '../../../../core/models/json.dart';
import '../airport.dart';

class AirportsResponse {
  final List<Airport> data;
  const AirportsResponse(this.data);

  factory AirportsResponse.fromJson(Json json) => AirportsResponse([
    for (final e in json['data'] as List) Airport.fromJson(asJson(e)),
  ]);
}
