import '../../../../core/models/json.dart';

class LookupOtpRequest {
  final String mobile;
  const LookupOtpRequest(this.mobile);

  Json toJson() => {'mobile': mobile};
}
