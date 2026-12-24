import '../../../core/models/json.dart';

class Airport {
  final String code, city;
  const Airport(this.code, this.city);
  factory Airport.fromJson(Json j) =>
      Airport(asString(j['code']), asString(j['city']));
}
