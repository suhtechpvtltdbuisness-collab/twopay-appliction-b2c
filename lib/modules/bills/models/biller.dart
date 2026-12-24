import '../../../core/models/json.dart';
import 'biller_input.dart';
import 'payment_mode.dart';

class Biller {
  final String id,
      name,
      categoryName,
      fetchRequirement,
      validationRequirement,
      exactness;
  final bool quickPay, hasPlans;
  final List<BillerInput> inputs;
  final List<PaymentMode> paymentModes;

  const Biller({
    required this.id,
    required this.name,
    this.categoryName = '',
    this.fetchRequirement = '',
    this.validationRequirement = '',
    this.exactness = '',
    this.quickPay = false,
    this.hasPlans = false,
    this.inputs = const [],
    this.paymentModes = const [],
  });

  factory Biller.fromJson(Json j) => Biller(
    id: asString(j['id']),
    name: asString(j['name']),
    categoryName: asString(j['categoryName']),
    fetchRequirement: asString(j['fetchRequirement']),
    validationRequirement: asString(j['validationRequirement']),
    exactness: asString(j['exactness']),
    quickPay: j['quickPay'] == true,
    hasPlans: j['hasPlans'] == true,
    inputs: [
      for (final e in j['inputs'] as List? ?? const [])
        BillerInput.fromJson(asJson(e)),
    ],
    paymentModes: [
      for (final e in j['paymentModes'] as List? ?? const [])
        PaymentMode.fromJson(asJson(e)),
    ],
  );

  bool get canFetch =>
      fetchRequirement == 'MANDATORY' || fetchRequirement == 'OPTIONAL';
  bool get mustValidate => validationRequirement == 'MANDATORY';
}
