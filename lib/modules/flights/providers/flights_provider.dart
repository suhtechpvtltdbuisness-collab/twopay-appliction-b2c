import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/format.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../constants/app_defaults.dart';
import '../repository/flights_repository.dart';
import '../../../core/models/contact.dart';
import '../../../core/models/seat.dart';
import '../../../core/models/traveller.dart';
import '../models/airport.dart';
import '../models/flight_offer.dart';
import '../models/requests/book_flight_request.dart';
import '../models/requests/flight_search_request.dart';
import '../models/requests/offer_preview_request.dart';

/// One direction of the trip being booked.
class Leg {
  final FlightOffer offer;
  final List<Seat> seats;

  /// Set once the server has created the booking.
  final String orderId;
  const Leg(this.offer, {this.seats = const [], this.orderId = ''});

  Leg copyWith({List<Seat>? seats, String? orderId}) =>
      Leg(offer, seats: seats ?? this.seats, orderId: orderId ?? this.orderId);
}

/// The search and booking currently in progress.
class FlightDraft {
  final bool roundTrip;
  final Airport from, to;
  final DateTime departOn, returnOn;
  final int adults, children, infants;
  final Leg? outbound, inbound;
  final List<Traveller> travellers;
  final Contact contact;
  final String offerCode;
  final int discountPaise;

  const FlightDraft({
    required this.roundTrip,
    required this.from,
    required this.to,
    required this.departOn,
    required this.returnOn,
    this.adults = 1,
    this.children = 0,
    this.infants = 0,
    this.outbound,
    this.inbound,
    this.travellers = const [Traveller()],
    this.contact = const Contact('', ''),
    this.offerCode = '',
    this.discountPaise = 0,
  });

  FlightDraft copyWith({
    bool? roundTrip,
    Airport? from,
    Airport? to,
    DateTime? departOn,
    DateTime? returnOn,
    int? adults,
    int? children,
    int? infants,
    Leg? Function()? outbound,
    Leg? Function()? inbound,
    List<Traveller>? travellers,
    Contact? contact,
    String? offerCode,
    int? discountPaise,
  }) => FlightDraft(
    roundTrip: roundTrip ?? this.roundTrip,
    from: from ?? this.from,
    to: to ?? this.to,
    departOn: departOn ?? this.departOn,
    returnOn: returnOn ?? this.returnOn,
    adults: adults ?? this.adults,
    children: children ?? this.children,
    infants: infants ?? this.infants,
    outbound: outbound != null ? outbound() : this.outbound,
    inbound: inbound != null ? inbound() : this.inbound,
    travellers: travellers ?? this.travellers,
    contact: contact ?? this.contact,
    offerCode: offerCode ?? this.offerCode,
    discountPaise: discountPaise ?? this.discountPaise,
  );

  int get headCount => adults + children + infants;

  /// Infants travel on a lap.
  int get seatCount => adults + children;

  String get headLabel => [
    '$adults adult${adults == 1 ? '' : 's'}',
    if (children > 0) '$children child${children == 1 ? '' : 'ren'}',
    if (infants > 0) '$infants infant${infants == 1 ? '' : 's'}',
  ].join(', ');

  List<Leg> get legs => [?outbound, if (roundTrip) ?inbound];

  /// An estimate from the quoted fares. The created order has the final price.
  int legFare(Leg leg) {
    if (leg.seats.isEmpty) return leg.offer.totalPaise ?? leg.offer.farePaise * headCount;
    return leg.seats.fold(0, (s, seat) => s + seat.farePaise) +
        leg.offer.farePaise * (headCount - leg.seats.length);
  }

  int get total => legs.fold(0, (s, l) => s + legFare(l)) - discountPaise;
}

/// The age on the day of travel.
int ageOn(DateTime dob, DateTime day) {
  final had = day.month > dob.month || (day.month == dob.month && day.day >= dob.day);
  return day.year - dob.year - (had ? 0 : 1);
}

class FlightsNotifier extends Notifier<FlightDraft> {
  @override
  FlightDraft build() {
    // A new user starts with a clean draft.
    ref.watch(authProvider);
    return FlightDraft(
      roundTrip: false,
      from: const Airport(defaultFromCity, 'Hyderabad'),
      to: const Airport(defaultToCity, 'New Delhi'),
      departOn: today().add(const Duration(days: 7)),
      returnOn: today().add(const Duration(days: 11)),
    );
  }

  /// Quotes belong to one search, so changing it drops the chosen flights.
  void _search(FlightDraft next) => state = next.copyWith(
    outbound: () => null,
    inbound: () => null,
    offerCode: '',
    discountPaise: 0,
  );

  void setRoundTrip(bool value) => _search(state.copyWith(roundTrip: value));
  void swap() => _search(state.copyWith(from: state.to, to: state.from));

  void setAirport(Airport a, {required bool isFrom}) {
    final other = isFrom ? state.to : state.from;
    if (a.code == other.code) return swap();
    _search(isFrom ? state.copyWith(from: a) : state.copyWith(to: a));
  }

  void setDeparture(DateTime d) => _search(state.copyWith(
    departOn: d,
    returnOn: state.returnOn.isBefore(d) ? d : state.returnOn,
  ));

  void setReturn(DateTime d) => _search(state.copyWith(returnOn: d, roundTrip: true));

  void setPassengers({int? adults, int? children, int? infants}) {
    final next = state.copyWith(adults: adults, children: children, infants: infants);
    _search(next.copyWith(travellers: [
      for (var i = 0; i < next.headCount; i++)
        i < state.travellers.length ? state.travellers[i] : const Traveller(),
    ]));
  }

  void chooseFlight(FlightOffer offer, {required int leg}) {
    state = leg == 0
        ? state.copyWith(outbound: () => Leg(offer), offerCode: '', discountPaise: 0)
        : state.copyWith(inbound: () => Leg(offer), offerCode: '', discountPaise: 0);
  }

  /// Gives the seat to the next traveller, or frees it if already chosen.
  void toggleSeat(Seat seat, {required int leg}) {
    final seats = [...(leg == 0 ? state.outbound! : state.inbound!).seats];
    final at = seats.indexWhere((s) => s.number == seat.number);
    if (at >= 0) {
      seats.removeAt(at);
    } else {
      if (seats.length >= state.seatCount) return;
      seats.add(seat);
    }
    _setSeats(seats, leg);
  }

  void clearSeats({required int leg}) => _setSeats(const [], leg);

  void _setSeats(List<Seat> seats, int leg) {
    final next = leg == 0
        ? state.copyWith(outbound: () => state.outbound!.copyWith(seats: seats))
        : state.copyWith(inbound: () => state.inbound!.copyWith(seats: seats));
    state = _unbooked(next.copyWith(discountPaise: 0, offerCode: ''));
  }

  /// An edit makes any created booking out of date, so it is booked again.
  static FlightDraft _unbooked(FlightDraft d) => d.copyWith(
    outbound: () => d.outbound?.copyWith(orderId: ''),
    inbound: () => d.inbound?.copyWith(orderId: ''),
  );

  void setTraveller(int index, Traveller traveller) => state = _unbooked(state.copyWith(
    travellers: [
      for (final (i, t) in state.travellers.indexed) i == index ? traveller : t,
    ],
  ));

  void setContact(Contact contact) {
    if (contact.mobile == state.contact.mobile && contact.email == state.contact.email) return;
    state = _unbooked(state.copyWith(contact: contact));
  }

  Future<void> applyOffer(String code) async {
    final preview = await ref.read(flightsRepositoryProvider).previewOffer(
      OfferPreviewRequest(code: code, quoteId: state.outbound!.offer.quoteId, travellers: state.headCount),
    );
    state = _unbooked(state.copyWith(offerCode: code, discountPaise: preview.discountPaise));
  }

  void removeOffer() => state = _unbooked(state.copyWith(offerCode: '', discountPaise: 0));

  /// Why the travellers cannot be booked, or null when they can.
  String? checkTravellers() {
    var adults = 0, children = 0, infants = 0;
    for (final (i, t) in state.travellers.indexed) {
      if (t.name.trim().isEmpty) return 'Enter the name of passenger ${i + 1}';
      if (t.dob == null) return 'Choose the date of birth of ${t.name}';
      if (t.gender.isEmpty) return 'Choose the gender of ${t.name}';
      final age = ageOn(t.dob!, state.departOn);
      if (age >= 12) {
        adults++;
      } else if (age >= 2) {
        children++;
      } else {
        infants++;
      }
    }
    if (adults != state.adults || children != state.children || infants != state.infants) {
      return 'Ages must match your search: ${state.headLabel}';
    }
    return null;
  }

  /// Creates one booking per direction. A direction already booked is kept, so
  /// trying again after a failure cannot book it twice.
  Future<void> book() async {
    for (var i = 0; i < state.legs.length; i++) {
      final leg = state.legs[i];
      if (leg.orderId.isNotEmpty) continue;
      var seated = 0;
      final travellers = [
        for (final t in state.travellers)
          t.copyWith(
            age: ageOn(t.dob!, state.departOn),
            seat: ageOn(t.dob!, state.departOn) >= 2 && seated < leg.seats.length
                ? leg.seats[seated++].number
                : '',
          ),
      ];
      final created = await ref.read(flightsRepositoryProvider).bookFlight(
        BookFlightRequest(
          quoteId: leg.offer.quoteId,
          travellers: travellers,
          contact: state.contact,
          offerCode: i == 0 ? state.offerCode : '',
        ),
      );
      final booked = leg.copyWith(orderId: created.orderId);
      state = i == 0 ? state.copyWith(outbound: () => booked) : state.copyWith(inbound: () => booked);
    }
  }
}

/// Lives for the whole app so the choice survives moving between screens.
final flightsProvider = NotifierProvider<FlightsNotifier, FlightDraft>(
  FlightsNotifier.new,
);

final flightResultsProvider = FutureProvider.autoDispose.family<List<FlightOffer>, int>((ref, leg) async {
  // Only the search fields reload the results, not the seat or passenger edits.
  final s = ref.watch(flightsProvider.select((d) => (
    from: d.from.code,
    to: d.to.code,
    out: d.departOn,
    back: d.returnOn,
    adults: d.adults,
    children: d.children,
    infants: d.infants,
  )));
  final response = await ref.watch(flightsRepositoryProvider).searchFlights(
    FlightSearchRequest(
      from: leg == 0 ? s.from : s.to,
      to: leg == 0 ? s.to : s.from,
      date: apiDate(leg == 0 ? s.out : s.back),
      adults: s.adults,
      children: s.children,
      infants: s.infants,
    ),
  );
  return response.data;
});

final flightSeatsProvider = FutureProvider.autoDispose.family<List<Seat>, String>(
  (ref, quoteId) async => (await ref.watch(flightsRepositoryProvider).flightSeats(quoteId)).data,
);

final airportsProvider = FutureProvider.autoDispose<List<Airport>>(
  (ref) async => (await ref.watch(flightsRepositoryProvider).airports()).data,
);
