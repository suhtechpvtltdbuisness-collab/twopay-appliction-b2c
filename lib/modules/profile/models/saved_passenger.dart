import '../../../core/models/json.dart';

class SavedPassenger {
  final String id, name, gender;
  final int age;
  const SavedPassenger(this.id, this.name, this.age, this.gender);

  factory SavedPassenger.fromJson(Json j) => SavedPassenger(
    asString(j['id']),
    asString(j['name']),
    asInt(j['age']) ?? 0,
    asString(j['gender']),
  );
}
