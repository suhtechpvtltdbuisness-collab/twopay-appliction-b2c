import '../../../../core/models/json.dart';

class RaiseTicketRequest {
  final String subject, message;
  const RaiseTicketRequest({required this.subject, required this.message});

  Json toJson() => {'subject': subject, 'message': message};
}
