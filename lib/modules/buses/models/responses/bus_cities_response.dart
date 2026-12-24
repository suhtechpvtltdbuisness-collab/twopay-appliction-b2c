import '../../../../core/models/json.dart';

class BusCitiesResponse {
  final List<String> data;
  const BusCitiesResponse(this.data);

  factory BusCitiesResponse.fromJson(Json json) =>
      BusCitiesResponse(asStrings(json['data']));
}
