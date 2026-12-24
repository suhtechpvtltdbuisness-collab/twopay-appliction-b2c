import '../models/json.dart';

/// For calls where only success matters.
class BasicResponse {
  final bool success;
  final String message;
  const BasicResponse({required this.success, this.message = ''});

  factory BasicResponse.fromJson(Json json) => BasicResponse(
    success: json['success'] == true,
    message: asString(json['message']),
  );
}
