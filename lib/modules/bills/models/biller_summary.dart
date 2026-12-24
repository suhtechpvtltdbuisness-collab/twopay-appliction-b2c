import '../../../core/models/json.dart';

class BillerSummary {
  final String id, name, idLabel;
  const BillerSummary(this.id, this.name, this.idLabel);
  factory BillerSummary.fromJson(Json j) => BillerSummary(
    asString(j['id']),
    asString(j['name']),
    asString(j['idLabel']),
  );
}
