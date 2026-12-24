import '../../../core/models/json.dart';

class Operator {
  final String id, name;
  const Operator(this.id, this.name);
  factory Operator.fromJson(Json j) =>
      Operator(asString(j['id']), asString(j['name']));
}
