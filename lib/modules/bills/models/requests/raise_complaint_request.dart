import '../../../../core/models/json.dart';

class RaiseComplaintRequest {
  final String txnRefId, disposition, description;
  const RaiseComplaintRequest({
    required this.txnRefId,
    required this.disposition,
    required this.description,
  });

  Json toJson() => {
    'txnRefId': txnRefId,
    'disposition': disposition,
    'description': description,
  };
}
