import '../../../../core/models/json.dart';

class ResendOtpRequest {
  final String requestId;
  const ResendOtpRequest(this.requestId);

  Json toJson() => {'requestId': requestId};
}
