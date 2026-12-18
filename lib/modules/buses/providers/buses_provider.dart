import 'package:flutter_riverpod/flutter_riverpod.dart';

class BusesState {
  final DateTime date;
  const BusesState({required this.date});
}

class BusesNotifier extends Notifier<BusesState> {
  @override
  BusesState build() =>
      BusesState(date: DateTime.now().add(const Duration(days: 1)));

  void setDate(DateTime date) => state = BusesState(date: date);
}

final busesProvider = NotifierProvider.autoDispose<BusesNotifier, BusesState>(
  BusesNotifier.new,
);
