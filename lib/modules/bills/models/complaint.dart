import '../../../core/models/json.dart';

class Complaint {
  final String complaintId, status, disposition, assignedTo, txnRefId;
  const Complaint({
    required this.complaintId,
    this.status = '',
    this.disposition = '',
    this.assignedTo = '',
    this.txnRefId = '',
  });

  factory Complaint.fromJson(Json j) => Complaint(
    complaintId: asString(j['complaintId']),
    status: asString(j['status']),
    disposition: asString(j['disposition']),
    assignedTo: asString(j['assignedTo']),
    txnRefId: asString(j['txnRefId']),
  );
}
