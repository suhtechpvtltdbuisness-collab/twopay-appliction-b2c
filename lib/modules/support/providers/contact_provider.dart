import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/requests/contact_request.dart';
import '../repository/support_repository.dart';
import '../../../roots/routes.dart';
import '../../../utils/ui_actions.dart';

/// The state is true while the message is being sent.
class ContactNotifier extends Notifier<bool> {
  String name = '', email = '', subject = '', message = '';

  @override
  bool build() => false;

  Future<void> send() async {
    hideKeyboard();
    if (name.isEmpty || subject.isEmpty || message.isEmpty) return toast('Fill in every field');
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) return toast('Enter a valid email address');
    state = true;
    await guard(ref, () async {
      await ref.read(supportRepositoryProvider).contact(
        ContactRequest(name: name, email: email, subject: subject, message: message),
      );
      if (!ref.mounted) return;
      if (appNavigator.canPop()) {
        appNavigator.pop();
      } else {
        appNavigator.pushReplacementNamed(AppRoutes.home);
      }
      toast('Your message was sent.');
    });
    if (ref.mounted) state = false;
  }
}

final contactProvider = NotifierProvider.autoDispose<ContactNotifier, bool>(ContactNotifier.new);
