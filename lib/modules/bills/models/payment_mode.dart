import '../../../core/models/json.dart';

class PaymentMode {
  final String name;

  /// 0 means no limit.
  final int minPaise, maxPaise;
  const PaymentMode(this.name, [this.minPaise = 0, this.maxPaise = 0]);

  factory PaymentMode.fromJson(Json j) => PaymentMode(
    asString(j['name']),
    asInt(j['minPaise']) ?? 0,
    asInt(j['maxPaise']) ?? 0,
  );

  bool allows(int paise) =>
      paise >= minPaise && (maxPaise == 0 || paise <= maxPaise);
}
