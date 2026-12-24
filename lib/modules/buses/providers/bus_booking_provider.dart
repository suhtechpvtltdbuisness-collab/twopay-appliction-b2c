import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/contact.dart';
import '../../../core/models/seat.dart';
import '../../../core/models/traveller.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/bus_offer.dart';
import '../models/requests/book_bus_request.dart';
import '../models/requests/bus_search_request.dart';
import '../repository/buses_repository.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../utils/ui_actions.dart';
import '../../../widgets/input_card.dart';

class BusBookingState {
  final String? from, to, boarding, dropping;
  final DateTime date;
  final List<BusOffer>? results;
  final BusOffer? bus;
  final List<Seat> seats;

  /// The passenger of each chosen seat number.
  final Map<String, Traveller> chosen;
  final bool loading;

  const BusBookingState({
    required this.date,
    this.from,
    this.to,
    this.boarding,
    this.dropping,
    this.results,
    this.bus,
    this.seats = const [],
    this.chosen = const {},
    this.loading = false,
  });

  BusBookingState copyWith({
    String? from,
    String? to,
    String? Function()? boarding,
    String? Function()? dropping,
    DateTime? date,
    List<BusOffer>? Function()? results,
    BusOffer? Function()? bus,
    List<Seat>? seats,
    Map<String, Traveller>? chosen,
    bool? loading,
  }) => BusBookingState(
    from: from ?? this.from,
    to: to ?? this.to,
    boarding: boarding != null ? boarding() : this.boarding,
    dropping: dropping != null ? dropping() : this.dropping,
    date: date ?? this.date,
    results: results != null ? results() : this.results,
    bus: bus != null ? bus() : this.bus,
    seats: seats ?? this.seats,
    chosen: chosen ?? this.chosen,
    loading: loading ?? this.loading,
  );
}

/// Search, choose a bus, then seats, points and passengers.
class BusBookingNotifier extends Notifier<BusBookingState> {
  static const maxSeats = 6;

  String mobile = '';
  String email = '';

  @override
  BusBookingState build() {
    mobile = ref.read(authProvider) ?? '';
    return BusBookingState(date: today().add(const Duration(days: 1)));
  }

  void setFrom(String city) => state = state.copyWith(from: city);
  void setTo(String city) => state = state.copyWith(to: city);
  void setDate(DateTime date) => state = state.copyWith(date: date);
  void setBoarding(String point) => state = state.copyWith(boarding: () => point);
  void setDropping(String point) => state = state.copyWith(dropping: () => point);

  void toggleSeat(String number) {
    final chosen = {...state.chosen};
    if (chosen.remove(number) == null) {
      if (chosen.length >= maxSeats) return toast('Up to $maxSeats seats');
      chosen[number] = Traveller(seat: number);
    }
    state = state.copyWith(chosen: chosen);
  }

  void editPassenger(String number, Traveller Function(Traveller) change) =>
      state = state.copyWith(chosen: {...state.chosen, number: change(state.chosen[number]!)});

  /// Back walks through the steps before leaving the screen.
  void back() {
    if (state.bus != null) {
      state = state.copyWith(bus: () => null);
    } else if (state.results != null) {
      state = state.copyWith(results: () => null);
    } else if (appNavigator.canPop()) {
      appNavigator.pop();
    } else {
      appNavigator.pushReplacementNamed(AppRoutes.home);
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    state = state.copyWith(loading: true);
    await guard(ref, action);
    if (ref.mounted) state = state.copyWith(loading: false);
  }

  Future<void> search() async {
    final BusBookingState(:from, :to, :date) = state;
    if (from == null || to == null) return toast('Choose both cities');
    if (from == to) return toast('Choose two different cities');
    await _run(() async {
      final results = (await ref.read(busesRepositoryProvider).searchBuses(
        BusSearchRequest(from: from, to: to, date: apiDate(date)),
      )).data;
      if (ref.mounted) state = state.copyWith(results: () => results);
    });
  }

  Future<void> open(BusOffer bus) => _run(() async {
    final seats = (await ref.read(busesRepositoryProvider).busSeats(bus.quoteId)).data;
    if (!ref.mounted) return;
    state = state.copyWith(
      bus: () => bus,
      seats: seats,
      chosen: const {},
      boarding: () => null,
      dropping: () => null,
    );
  });

  Future<void> book() async {
    hideKeyboard();
    final BusBookingState(:bus, :chosen, :boarding, :dropping) = state;
    if (chosen.isEmpty) return toast('Select a seat');
    if (boarding == null) return toast('Select a boarding point');
    if (dropping == null) return toast('Select a dropping point');
    for (final p in chosen.values) {
      if (p.name.trim().isEmpty || p.gender.isEmpty || p.age == null || p.age! < 1) {
        return toast('Enter name, age and gender for seat ${p.seat}');
      }
    }
    if (!isValidMobile(mobile)) return toast('Enter a valid 10-digit mobile number');
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) return toast('Enter a valid email address');
    await _run(() async {
      final id = (await ref.read(busesRepositoryProvider).bookBus(
        BookBusRequest(
          quoteId: bus!.quoteId,
          boardingPoint: boarding,
          droppingPoint: dropping,
          passengers: chosen.values.toList(),
          contact: Contact(mobileDigits(mobile), email),
        ),
      )).orderId;
      if (ref.mounted) appNavigator.pushNamed(AppRoutes.review, arguments: id);
    });
  }
}

final busBookingProvider = NotifierProvider.autoDispose<BusBookingNotifier, BusBookingState>(
  BusBookingNotifier.new,
);
