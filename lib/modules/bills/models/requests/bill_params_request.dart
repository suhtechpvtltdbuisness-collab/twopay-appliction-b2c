import '../../../../core/models/json.dart';

/// Identifies a customer at a biller, used to fetch or validate a bill.
class BillParamsRequest {
  final String billerId;
  final Map<String, String> params;
  const BillParamsRequest(this.billerId, this.params);

  Json toJson() => {
    'billerId': billerId,
    'params': [
      for (final MapEntry(:key, :value) in params.entries)
        {'name': key, 'value': value},
    ],
  };
}
