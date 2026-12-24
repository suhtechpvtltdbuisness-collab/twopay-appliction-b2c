import '../../../../core/models/json.dart';
import '../complaint.dart';

class ComplaintsResponse {
  final List<Complaint> data;
  const ComplaintsResponse(this.data);

  factory ComplaintsResponse.fromJson(Json json) => ComplaintsResponse([
    for (final e in json['data'] as List) Complaint.fromJson(asJson(e)),
  ]);
}
