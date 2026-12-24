import '../../../../core/models/json.dart';

class DestinationsResponse {
  final List<String> data;
  const DestinationsResponse(this.data);

  factory DestinationsResponse.fromJson(Json json) =>
      DestinationsResponse(asStrings(json['data']));
}
