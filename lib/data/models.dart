/// Plain models shared by the mock repository and the future API client.
library;

class Airport {
  final String code, city, name;
  const Airport(this.code, this.city, this.name);
}

class Flight {
  final String airline, number, depart, arrive, duration;

  /// Base fare per adult, before GST.
  final int baseFare;
  const Flight(
    this.airline,
    this.number,
    this.depart,
    this.arrive,
    this.duration,
    this.baseFare,
  );

  int get fareWithGst => baseFare + baseFare * 5 ~/ 100;
}

class Passenger {
  final String name;
  const Passenger(this.name);
}

class Leg {
  final Flight flight;
  final Airport from, to;
  final DateTime date;
  final List<String> seats;
  const Leg(this.flight, this.from, this.to, this.date, [this.seats = const []]);

  Leg withSeats(List<String> s) => Leg(flight, from, to, date, s);

  int get seatCharges => seats.where(isPremiumSeat).length * premiumSeatPrice;
}

const premiumSeatPrice = 650;
const convenienceFeePerAdultPerLeg = 199;

bool isPremiumSeat(String seat) =>
    seat.startsWith(RegExp(r'[89]')) && seat.length == 2;

class Fare {
  final int base, gst, convenience, seats;
  const Fare(this.base, this.gst, this.convenience, this.seats);

  factory Fare.of(List<Leg> legs, int adults) {
    final base = legs.fold(0, (s, l) => s + l.flight.baseFare * adults);
    return Fare(
      base,
      base * 5 ~/ 100,
      legs.length * adults * convenienceFeePerAdultPerLeg,
      legs.fold(0, (s, l) => s + l.seatCharges),
    );
  }

  int get total => base + gst + convenience + seats;
}

class Booking {
  final String reference;
  final List<Leg> legs;
  final List<Passenger> passengers;
  const Booking(this.reference, this.legs, this.passengers);

  bool get roundTrip => legs.length == 2;
  Fare get fare => Fare.of(legs, passengers.length);
}

enum PaymentKind { recharge, bus, bill }

/// Something the customer is about to pay for.
class PaymentOrder {
  final PaymentKind kind;
  final int amount;
  final String reference;
  final String title, kicker, subtitle;
  final List<({String label, String value, String note})> details;
  final String doneTitle, doneLabel, doneValue, doneNote;
  final String historyTitle;

  const PaymentOrder({
    required this.kind,
    required this.amount,
    required this.reference,
    required this.title,
    required this.kicker,
    required this.subtitle,
    required this.details,
    required this.doneTitle,
    required this.doneLabel,
    required this.doneValue,
    required this.doneNote,
    required this.historyTitle,
  });
}

enum ActivityType { flight, bill, bus, recharge }

class Activity {
  final ActivityType type;
  final String title, status;
  final bool pending;

  /// The order behind this entry, when it can be reopened.
  final PaymentOrder? order;
  final String? bookingReference;

  const Activity(
    this.type,
    this.title,
    this.status, {
    this.pending = false,
    this.order,
    this.bookingReference,
  });
}

class BillCategory {
  final String name, biller, account, reference;
  final int amount;
  const BillCategory(
    this.name,
    this.biller,
    this.account,
    this.amount,
    this.reference,
  );
}

class RechargePlan {
  final int price;
  final String data, benefits, reference;
  const RechargePlan(this.price, this.data, this.benefits, this.reference);
}
