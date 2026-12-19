import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/demo_data.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';

/// The search and booking currently in progress.
class FlightDraft {
  final bool roundTrip;
  final Airport from, to;
  final DateTime departOn, returnOn;
  final Leg? outbound, inbound;
  final List<Passenger> travellers;

  const FlightDraft({
    required this.roundTrip,
    required this.from,
    required this.to,
    required this.departOn,
    required this.returnOn,
    required this.travellers,
    this.outbound,
    this.inbound,
  });

  FlightDraft copyWith({
    bool? roundTrip,
    Airport? from,
    Airport? to,
    DateTime? departOn,
    DateTime? returnOn,
    Leg? outbound,
    Leg? inbound,
    List<Passenger>? travellers,
  }) => FlightDraft(
    roundTrip: roundTrip ?? this.roundTrip,
    from: from ?? this.from,
    to: to ?? this.to,
    departOn: departOn ?? this.departOn,
    returnOn: returnOn ?? this.returnOn,
    outbound: outbound ?? this.outbound,
    inbound: inbound ?? this.inbound,
    travellers: travellers ?? this.travellers,
  );

  List<Leg> get legs => [?outbound, if (roundTrip) ?inbound];
  Fare get fare => Fare.of(legs, travellers.length);

  /// The mock fares only exist for this route.
  bool get isDemoRoute => from.code == hyderabad.code && to.code == delhi.code;
}

class FlightsNotifier extends Notifier<FlightDraft> {
  @override
  FlightDraft build() => FlightDraft(
    roundTrip: true,
    from: hyderabad,
    to: delhi,
    departOn: departureDate,
    returnOn: returnDate,
    travellers: passengers,
  );

  void setRoundTrip(bool value) => state = state.copyWith(roundTrip: value);
  void swap() => state = state.copyWith(from: state.to, to: state.from);
  void restoreRoute() => state = state.copyWith(from: hyderabad, to: delhi);

  void setAirport(Airport a, {required bool isFrom}) {
    final other = isFrom ? state.to : state.from;
    if (a.code == other.code) return swap();
    state = isFrom ? state.copyWith(from: a) : state.copyWith(to: a);
  }

  void setDeparture(DateTime d) => state = state.copyWith(departOn: d);
  void setReturn(DateTime d) => state = state.copyWith(returnOn: d, roundTrip: true);

  /// Starts a fresh selection for one direction.
  void chooseFlight(Flight flight, {required int leg}) {
    state = leg == 0
        ? state.copyWith(outbound: Leg(flight, state.from, state.to, state.departOn))
        : state.copyWith(inbound: Leg(flight, state.to, state.from, state.returnOn));
  }

  /// Gives the seat to the next traveller, or frees it if already chosen.
  void toggleSeat(String seat, {required int leg}) {
    final current = leg == 0 ? state.outbound! : state.inbound!;
    final seats = [...current.seats];
    if (!seats.remove(seat)) {
      if (seats.length >= state.travellers.length) return;
      seats.add(seat);
    }
    _setSeats(seats, leg);
  }

  void clearSeats({required int leg}) => _setSeats(const [], leg);

  void _setSeats(List<String> seats, int leg) => state = leg == 0
      ? state.copyWith(outbound: state.outbound!.withSeats(seats))
      : state.copyWith(inbound: state.inbound!.withSeats(seats));

  void renameTraveller(int index, String name) => state = state.copyWith(
    travellers: [
      for (final (i, p) in state.travellers.indexed)
        i == index ? Passenger(name) : p,
    ],
  );

  Future<Booking> pay() async {
    final booking = await ref.read(repositoryProvider).bookFlight(state.legs, state.travellers);
    ref.read(bookingsProvider.notifier).save(booking);
    return booking;
  }
}

/// Lives for the whole app so the choice survives moving between screens.
final flightsProvider = NotifierProvider<FlightsNotifier, FlightDraft>(
  FlightsNotifier.new,
);

final flightResultsProvider = FutureProvider.family<List<Flight>, int>(
  (ref, leg) => ref.watch(repositoryProvider).searchFlights(returnLeg: leg == 1),
);
