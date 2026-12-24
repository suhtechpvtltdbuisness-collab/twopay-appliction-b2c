import '../../../../core/models/json.dart';

class LogoutRequest {
  final String refreshToken;
  const LogoutRequest(this.refreshToken);

  Json toJson() => {'refreshToken': refreshToken};
}
