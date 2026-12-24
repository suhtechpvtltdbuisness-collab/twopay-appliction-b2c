import '../../../../core/models/json.dart';

class RaiseComplaintResponse {
  final String complaintId;
  const RaiseComplaintResponse(this.complaintId);

  factory RaiseComplaintResponse.fromJson(Json json) =>
      RaiseComplaintResponse(asString(asJson(json['data'])['complaintId']));
}
