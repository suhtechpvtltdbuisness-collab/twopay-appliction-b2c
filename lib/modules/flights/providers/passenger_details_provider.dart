import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/contact.dart';
import '../../auth/providers/auth_provider.dart';
import 'flights_provider.dart';
import '../../profile/repository/profile_repository.dart';
import '../../../roots/routes.dart';
import '../../../utils/ui_actions.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';

/// The state counts filled-in saved passengers, to rebuild the name fields.
class PassengerDetailsNotifier extends Notifier<int> {
  String email = '';
  String mobile = '';

  @override
  int build() {
    final contact = ref.read(flightsProvider).contact;
    email = contact.email;
    mobile = contact.mobile.isNotEmpty ? contact.mobile : ref.read(authProvider) ?? '';
    return 0;
  }

  Future<void> useSaved(int index) => guard(ref, () async {
    final saved = (await ref.read(profileRepositoryProvider).passengers()).data;
    if (!ref.mounted) return;
    if (saved.isEmpty) return toast('No saved passengers yet');
    final labels = [for (final (i, p) in saved.indexed) '${i + 1}. ${p.name} · ${p.age}'];
    // The navigator outlives every screen.
    // ignore: use_build_context_synchronously
    final v = await pickOption(appContext, 'Saved passengers', labels);
    if (v == null || !ref.mounted) return;
    final p = saved[labels.indexOf(v)];
    final current = ref.read(flightsProvider).travellers[index];
    ref.read(flightsProvider.notifier).setTraveller(index, current.copyWith(name: p.name, gender: p.gender));
    state++;
  });

  void review() {
    hideKeyboard();
    final flights = ref.read(flightsProvider.notifier);
    final problem = flights.checkTravellers();
    if (problem != null) return toast(problem);
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) return toast('Enter a valid email address');
    if (!isValidMobile(mobile)) return toast('Enter a valid 10-digit mobile number');
    flights.setContact(Contact(mobileDigits(mobile), email));
    appNavigator.pushNamed(AppRoutes.fare);
  }
}

final passengerDetailsProvider = NotifierProvider.autoDispose<PassengerDetailsNotifier, int>(
  PassengerDetailsNotifier.new,
);
