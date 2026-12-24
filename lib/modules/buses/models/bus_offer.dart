import '../../../core/models/json.dart';

class BusOffer {
  final String quoteId, operator, from, to;
  final DateTime departureAt, arrivalAt;
  final int farePaise;
  final List<String> boardingPoints, droppingPoints;

  const BusOffer({
    required this.quoteId,
    required this.operator,
    required this.from,
    required this.to,
    required this.departureAt,
    required this.arrivalAt,
    required this.farePaise,
    required this.boardingPoints,
    required this.droppingPoints,
  });

  factory BusOffer.fromJson(Json j) => BusOffer(
    quoteId: asString(j['quoteId']),
    operator: asString(j['operator']),
    from: asString(j['from']),
    to: asString(j['to']),
    departureAt: asDate(j['departureAt']) ?? DateTime(1970),
    arrivalAt: asDate(j['arrivalAt']) ?? DateTime(1970),
    farePaise: asInt(j['farePaise']) ?? 0,
    boardingPoints: asStrings(j['boardingPoints']),
    droppingPoints: asStrings(j['droppingPoints']),
  );
}
