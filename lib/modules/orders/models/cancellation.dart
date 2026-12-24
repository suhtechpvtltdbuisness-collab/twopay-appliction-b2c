import '../../../core/models/json.dart';

class Cancellation {
  final int? chargePaise, refundPaise;
  const Cancellation(this.chargePaise, this.refundPaise);
  factory Cancellation.fromJson(Json j) =>
      Cancellation(asInt(j['chargePaise']), asInt(j['refundPaise']));
}
