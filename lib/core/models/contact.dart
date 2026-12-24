import 'json.dart';

class Contact {
  final String mobile, email;
  const Contact(this.mobile, this.email);
  Json toJson() => {'mobile': mobile, 'email': email};
}
