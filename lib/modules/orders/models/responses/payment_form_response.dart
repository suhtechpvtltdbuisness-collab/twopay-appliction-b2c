import '../../../../core/models/json.dart';

/// The gateway form to submit.
class PaymentFormResponse {
  final String action;
  final Map<String, String> fields;
  const PaymentFormResponse({required this.action, required this.fields});

  factory PaymentFormResponse.fromJson(Json json) {
    final data = asJson(json['data']);
    return PaymentFormResponse(
      action: asString(data['action']),
      fields: {
        for (final e in asJson(data['fields']).entries) e.key: '${e.value}',
      },
    );
  }
}
