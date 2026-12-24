import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/api_constants.dart';
import '../../../core/responses/basic_response.dart';
import '../../../core/responses/otp_response.dart';
import '../models/requests/logout_request.dart';
import '../models/requests/resend_otp_request.dart';
import '../models/requests/send_otp_request.dart';
import '../models/requests/verify_otp_request.dart';
import '../models/responses/user_response.dart';
import '../models/responses/verify_otp_response.dart';
import '../../../services/api_service.dart';

class AuthRepository {
  final _dio = ApiService.dio;

  Future<OtpResponse> sendOtp(SendOtpRequest request) async {
    final response = await _dio.post(
      ApiConstants.sendOtp,
      data: request.toJson(),
    );
    return OtpResponse.fromJson(response.data);
  }

  Future<OtpResponse> resendOtp(ResendOtpRequest request) async {
    final response = await _dio.post(
      ApiConstants.resendOtp,
      data: request.toJson(),
    );
    return OtpResponse.fromJson(response.data, requestId: request.requestId);
  }

  /// Signs in and stores the session tokens.
  Future<VerifyOtpResponse> verifyOtp(VerifyOtpRequest request) async {
    final response = await _dio.post(
      ApiConstants.verifyOtp,
      data: request.toJson(),
    );
    await ApiService.saveTokens(response.data['data']);
    return VerifyOtpResponse.fromJson(response.data);
  }

  Future<UserResponse> me() async {
    final response = await _dio.get(ApiConstants.me);
    return UserResponse.fromJson(response.data);
  }

  Future<BasicResponse> logout(LogoutRequest request) async {
    final response = await _dio.post(
      ApiConstants.logout,
      data: request.toJson(),
    );
    return BasicResponse.fromJson(response.data);
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(),
);
