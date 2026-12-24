import '../../../../core/models/json.dart';
import '../complaint.dart';

class ComplaintResponse {
  final Complaint data;
  const ComplaintResponse(this.data);

  factory ComplaintResponse.fromJson(Json json) =>
      ComplaintResponse(Complaint.fromJson(asJson(json['data'])));
}
