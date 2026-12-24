import '../../../../core/models/json.dart';
import '../user.dart';

class VerifyOtpResponse {
  final User user;
  final bool isNew;
  const VerifyOtpResponse({required this.user, required this.isNew});

  factory VerifyOtpResponse.fromJson(Json json) {
    final data = asJson(json['data']);
    return VerifyOtpResponse(
      user: User.fromJson(asJson(data['user'])),
      isNew: data['isNewCustomer'] == true,
    );
  }
}
