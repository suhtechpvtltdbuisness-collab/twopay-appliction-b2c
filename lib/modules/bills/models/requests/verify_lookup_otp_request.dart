import '../../../../core/models/json.dart';

class VerifyLookupOtpRequest {
  final String requestId, otp;
  const VerifyLookupOtpRequest({required this.requestId, required this.otp});

  Json toJson() => {'requestId': requestId, 'otp': otp};
}
