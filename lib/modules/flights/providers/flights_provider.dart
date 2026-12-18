import 'package:flutter_riverpod/flutter_riverpod.dart';

class FlightsState {
  final DateTime date;
  const FlightsState({required this.date});
}

class FlightsNotifier extends Notifier<FlightsState> {
  @override
  FlightsState build() =>
      FlightsState(date: DateTime.now().add(const Duration(days: 1)));

  void setDate(DateTime date) => state = FlightsState(date: date);
}

final flightsProvider =
    NotifierProvider.autoDispose<FlightsNotifier, FlightsState>(
      FlightsNotifier.new,
    );
