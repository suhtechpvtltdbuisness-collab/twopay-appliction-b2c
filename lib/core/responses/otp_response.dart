import '../models/json.dart';

/// [devOtp] only exists on development servers.
class OtpResponse {
  final String requestId, devOtp;
  final int resendAfter;
  const OtpResponse(this.requestId, {this.devOtp = '', this.resendAfter = 30});

  /// Resending does not send the id back, so it is passed in as [requestId].
  factory OtpResponse.fromJson(Json json, {String requestId = ''}) {
    final data = asJson(json['data']);
    return OtpResponse(
      asString(data['requestId'] ?? requestId),
      devOtp: asString(data['devOtp']),
      resendAfter: asInt(data['resendAfterSeconds']) ?? 30,
    );
  }
}
