import '../../../core/models/json.dart';

class User {
  final String id, mobile, firstName, lastName, email;
  const User({
    this.id = '',
    this.mobile = '',
    this.firstName = '',
    this.lastName = '',
    this.email = '',
  });

  factory User.fromJson(Json j) => User(
    id: asString(j['id']),
    mobile: asString(j['mobile']),
    firstName: asString(j['firstName']),
    lastName: asString(j['lastName']),
    email: asString(j['email']),
  );

  String get name => '$firstName $lastName'.trim();
}
