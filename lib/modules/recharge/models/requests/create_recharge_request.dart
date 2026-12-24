import '../../../../core/models/json.dart';

class CreateRechargeRequest {
  final String mobile, operatorId, planId;
  const CreateRechargeRequest({
    required this.mobile,
    required this.operatorId,
    required this.planId,
  });

  Json toJson() => {
    'mobile': mobile,
    'operatorId': operatorId,
    'planId': planId,
  };
}
