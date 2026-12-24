import '../../../../core/models/json.dart';

class SavePassengerRequest {
  final String name, gender;
  final int age;
  const SavePassengerRequest({
    required this.name,
    required this.age,
    required this.gender,
  });

  Json toJson() => {'name': name, 'age': age, 'gender': gender};
}
