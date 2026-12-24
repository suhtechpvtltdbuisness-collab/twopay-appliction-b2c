import '../../../../core/models/json.dart';

class VerifyOtpRequest {
  final String requestId, otp;
  const VerifyOtpRequest({required this.requestId, required this.otp});

  Json toJson() => {'requestId': requestId, 'otp': otp};
}
