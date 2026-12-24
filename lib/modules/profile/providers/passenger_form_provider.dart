import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/requests/save_passenger_request.dart';
import '../models/saved_passenger.dart';
import 'profile_provider.dart';
import '../repository/profile_repository.dart';
import '../../../utils/ui_actions.dart';
import '../../../widgets/ui.dart';

/// [saved] counts saves, which clears the fields.
typedef PassengerFormState = ({String gender, bool loading, int saved});

class PassengerFormNotifier extends Notifier<PassengerFormState> {
  String name = '', age = '';

  @override
  PassengerFormState build() => (gender: '', loading: false, saved: 0);

  void setGender(String value) => state = (gender: value, loading: state.loading, saved: state.saved);

  void _loading(bool value) => state = (gender: state.gender, loading: value, saved: state.saved);

  Future<void> add() async {
    hideKeyboard();
    final years = int.tryParse(age);
    if (name.isEmpty) return toast('Enter the name');
    if (years == null || years < 0 || years > 120) return toast('Enter a valid age');
    if (state.gender.isEmpty) return toast('Choose the gender');
    _loading(true);
    await guard(ref, () async {
      await ref.read(profileRepositoryProvider).savePassenger(
        SavePassengerRequest(name: name, age: years, gender: state.gender),
      );
      if (!ref.mounted) return;
      ref.invalidate(savedPassengersProvider);
      name = age = '';
      state = (gender: '', loading: state.loading, saved: state.saved + 1);
    });
    if (ref.mounted) _loading(false);
  }

  Future<void> delete(SavedPassenger passenger) async {
    final v = await pickOption(appContext, 'Delete ${passenger.name}?', const ['Delete', 'Keep']);
    if (v != 'Delete' || !ref.mounted) return;
    await guard(ref, () async {
      await ref.read(profileRepositoryProvider).deletePassenger(passenger.id);
      if (ref.mounted) ref.invalidate(savedPassengersProvider);
    });
  }
}

final passengerFormProvider = NotifierProvider.autoDispose<PassengerFormNotifier, PassengerFormState>(
  PassengerFormNotifier.new,
);
