import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/snackbar_util.dart';
import '../../../widgets/trip_search_form.dart';
import '../providers/flights_provider.dart';

class FlightsScreen extends ConsumerStatefulWidget {
  const FlightsScreen({super.key});

  @override
  ConsumerState<FlightsScreen> createState() => _FlightsScreenState();
}

class _FlightsScreenState extends ConsumerState<FlightsScreen> {
  final _from = TextEditingController();
  final _to = TextEditingController();

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: ref.read(flightsProvider).date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) ref.read(flightsProvider.notifier).setDate(d);
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(flightsProvider).date;
    return TripSearchForm(
      title: 'Book Flights',
      subtitle: 'Where would you like to fly?',
      icon: Icons.flight_takeoff_rounded,
      from: _from,
      to: _to,
      date: date,
      onPickDate: _pickDate,
      searchLabel: 'Search Flights',
      onSearch: () => SnackbarUtil.showSuccess(
        'Coming soon',
        'Flights inventory API is not connected yet',
      ),
    );
  }
}
