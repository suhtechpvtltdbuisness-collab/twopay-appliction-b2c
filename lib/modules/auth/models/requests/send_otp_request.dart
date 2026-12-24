import '../../../../core/models/json.dart';

class SendOtpRequest {
  final String mobile;
  const SendOtpRequest(this.mobile);

  Json toJson() => {
    'countryCode': '+91',
    'mobile': mobile,
    'acceptedTerms': true,
  };
}
