import '../../../../core/models/json.dart';
import '../user.dart';

class UserResponse {
  final User data;
  const UserResponse(this.data);

  factory UserResponse.fromJson(Json json) =>
      UserResponse(User.fromJson(asJson(json['data'])));
}
