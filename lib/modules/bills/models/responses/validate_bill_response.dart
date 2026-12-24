import '../../../../core/models/json.dart';

class ValidateBillResponse {
  final String validationId;
  const ValidateBillResponse(this.validationId);

  factory ValidateBillResponse.fromJson(Json json) =>
      ValidateBillResponse(asString(asJson(json['data'])['validationId']));
}
