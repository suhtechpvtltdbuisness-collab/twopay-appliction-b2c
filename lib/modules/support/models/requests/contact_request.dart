import '../../../../core/models/json.dart';

class ContactRequest {
  final String name, email, subject, message;
  const ContactRequest({
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
  });

  Json toJson() => {
    'name': name,
    'email': email,
    'subject': subject,
    'message': message,
  };
}
