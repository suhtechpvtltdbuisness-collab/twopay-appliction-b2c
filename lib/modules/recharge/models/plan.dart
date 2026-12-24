import '../../../core/models/json.dart';

class Plan {
  final String id, validity, description;
  final int amountPaise;
  const Plan(this.id, this.amountPaise, this.validity, this.description);

  factory Plan.fromJson(Json j) => Plan(
    asString(j['id']),
    asInt(j['amountPaise']) ?? 0,
    asString(j['validity']),
    asString(j['description']),
  );
}
