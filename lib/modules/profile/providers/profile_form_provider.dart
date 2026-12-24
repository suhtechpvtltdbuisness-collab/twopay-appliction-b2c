import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/models/user.dart';
import '../models/requests/update_profile_request.dart';
import '../repository/profile_repository.dart';
import '../../../utils/ui_actions.dart';

/// The state is true while the profile is being saved.
class ProfileFormNotifier extends Notifier<bool> {
  ProfileFormNotifier(this.user);
  final User user;

  late String first = user.firstName;
  late String last = user.lastName;
  late String email = user.email;

  @override
  bool build() => false;

  Future<void> save() async {
    hideKeyboard();
    if (first.isEmpty || last.isEmpty) return toast('Enter your first and last name');
    if (email.isNotEmpty && !RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
      return toast('Enter a valid email address');
    }
    state = true;
    await guard(ref, () async {
      await ref.read(profileRepositoryProvider).updateProfile(
        UpdateProfileRequest(firstName: first, lastName: last, email: email),
      );
      if (ref.mounted) toast('Profile saved');
    });
    if (ref.mounted) state = false;
  }
}

final profileFormProvider = NotifierProvider.autoDispose.family<ProfileFormNotifier, bool, User>(
  ProfileFormNotifier.new,
);
