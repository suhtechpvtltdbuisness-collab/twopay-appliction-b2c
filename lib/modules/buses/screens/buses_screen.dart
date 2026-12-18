import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/snackbar_util.dart';
import '../../../widgets/trip_search_form.dart';
import '../providers/buses_provider.dart';

class BusesScreen extends ConsumerStatefulWidget {
  const BusesScreen({super.key});

  @override
  ConsumerState<BusesScreen> createState() => _BusesScreenState();
}

class _BusesScreenState extends ConsumerState<BusesScreen> {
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
      initialDate: ref.read(busesProvider).date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) ref.read(busesProvider.notifier).setDate(d);
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(busesProvider).date;
    return TripSearchForm(
      title: 'Book Buses',
      subtitle: 'Where would you like to go?',
      icon: Icons.directions_bus_rounded,
      from: _from,
      to: _to,
      date: date,
      onPickDate: _pickDate,
      searchLabel: 'Search Buses',
      onSearch: () => SnackbarUtil.showSuccess(
        'Coming soon',
        'Buses inventory API is not connected yet',
      ),
    );
  }
}
