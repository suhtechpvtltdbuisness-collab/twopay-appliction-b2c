import '../../../core/models/json.dart';

class FlightOffer {
  final String quoteId, airline, number, from, to, baggage;
  final DateTime departureAt, arrivalAt;

  /// Fare for one adult.
  final int farePaise;

  /// Fare for everyone searched, when the server sends it.
  final int? totalPaise;
  final bool refundable;

  const FlightOffer({
    required this.quoteId,
    required this.airline,
    required this.number,
    required this.from,
    required this.to,
    required this.departureAt,
    required this.arrivalAt,
    required this.farePaise,
    this.totalPaise,
    this.baggage = '',
    this.refundable = false,
  });

  factory FlightOffer.fromJson(Json j) => FlightOffer(
    quoteId: asString(j['quoteId']),
    airline: asString(j['airline']),
    number: asString(j['flightNumber']),
    from: asString(j['from']),
    to: asString(j['to']),
    departureAt: asDate(j['departureAt']) ?? DateTime(1970),
    arrivalAt: asDate(j['arrivalAt']) ?? DateTime(1970),
    farePaise: asInt(j['farePaise']) ?? 0,
    totalPaise: asInt(j['totalPaise']),
    baggage: asString(j['baggage']),
    refundable: j['refundable'] == true,
  );
}
