import 'json.dart';
import '../../utils/format.dart';

class Traveller {
  final String name, gender, seat;
  final int? age;
  final DateTime? dob;
  const Traveller({
    this.name = '',
    this.gender = '',
    this.seat = '',
    this.age,
    this.dob,
  });

  Traveller copyWith({
    String? name,
    String? gender,
    String? seat,
    int? age,
    DateTime? dob,
  }) => Traveller(
    name: name ?? this.name,
    gender: gender ?? this.gender,
    seat: seat ?? this.seat,
    age: age ?? this.age,
    dob: dob ?? this.dob,
  );

  Json toJson() => {
    'name': name.trim(),
    'age': age,
    'gender': gender,
    if (dob != null) 'dob': apiDate(dob!),
    if (seat.isNotEmpty) 'seat': seat,
  };
}
