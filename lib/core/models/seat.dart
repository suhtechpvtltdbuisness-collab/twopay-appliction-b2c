import 'json.dart';

/// A flight or bus seat. [farePaise] is the whole price for that traveller.
class Seat {
  final String number;
  final int farePaise;
  final bool available;
  const Seat(this.number, this.farePaise, {this.available = true});

  factory Seat.fromJson(Json j) => Seat(
    asString(j['number']),
    asInt(j['farePaise']) ?? 0,
    available: j['available'] != false,
  );
}
