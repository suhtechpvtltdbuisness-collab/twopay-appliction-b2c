import '../../../core/models/json.dart';

class BillerPlan {
  final String id, description;
  final int amountPaise;
  const BillerPlan(this.id, this.description, this.amountPaise);

  factory BillerPlan.fromJson(Json j) => BillerPlan(
    asString(j['id']),
    asString(j['description']),
    asInt(j['amountPaise']) ?? 0,
  );
}
