import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/requests/raise_ticket_request.dart';
import '../repository/support_repository.dart';
import '../../../roots/routes.dart';
import '../../../utils/ui_actions.dart';

class RaiseTicketNotifier extends Notifier<({String category, bool loading})> {
  String reference = '';
  String message = '';

  @override
  ({String category, bool loading}) build() => (category: 'Flight booking', loading: false);

  void setCategory(String value) => state = (category: value, loading: state.loading);

  void _loading(bool value) => state = (category: state.category, loading: value);

  Future<void> submit() async {
    hideKeyboard();
    if (message.isEmpty) return toast('Type a message');
    _loading(true);
    await guard(ref, () async {
      final category = state.category;
      final id = (await ref.read(supportRepositoryProvider).raiseTicket(
        RaiseTicketRequest(
          subject: category,
          message: [message, if (reference.isNotEmpty) '\nBooking / Transaction ID: $reference'].join('\n'),
        ),
      )).ticketId;
      if (!ref.mounted) return;
      appNavigator.pushReplacementNamed(AppRoutes.requestRecorded, arguments: (id, category));
    });
    if (ref.mounted) _loading(false);
  }
}

final raiseTicketProvider = NotifierProvider.autoDispose<RaiseTicketNotifier, ({String category, bool loading})>(
  RaiseTicketNotifier.new,
);
