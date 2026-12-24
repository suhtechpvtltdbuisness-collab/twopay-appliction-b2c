import '../../../../core/models/json.dart';

class ApplyOfferRequest {
  final String code;
  const ApplyOfferRequest(this.code);

  Json toJson() => {'code': code};
}
