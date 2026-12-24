import '../../../../core/models/json.dart';
import '../saved_passenger.dart';

class PassengersResponse {
  final List<SavedPassenger> data;
  const PassengersResponse(this.data);

  factory PassengersResponse.fromJson(Json json) => PassengersResponse([
    for (final e in json['data'] as List) SavedPassenger.fromJson(asJson(e)),
  ]);
}
