import '../../../../core/models/json.dart';

class VerifyLookupOtpResponse {
  final String lookupToken;
  const VerifyLookupOtpResponse(this.lookupToken);

  factory VerifyLookupOtpResponse.fromJson(Json json) =>
      VerifyLookupOtpResponse(asString(asJson(json['data'])['lookupToken']));
}
