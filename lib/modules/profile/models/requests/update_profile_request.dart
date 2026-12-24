import '../../../../core/models/json.dart';

class UpdateProfileRequest {
  final String firstName, lastName, email;
  const UpdateProfileRequest({
    required this.firstName,
    required this.lastName,
    this.email = '',
  });

  Json toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    if (email.isNotEmpty) 'email': email,
  };
}
