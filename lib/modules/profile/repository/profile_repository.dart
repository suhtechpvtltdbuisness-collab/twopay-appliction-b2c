import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/api_constants.dart';
import '../../../core/responses/basic_response.dart';
import '../models/requests/save_passenger_request.dart';
import '../models/requests/update_profile_request.dart';
import '../models/responses/passengers_response.dart';
import '../../../services/api_service.dart';

class ProfileRepository {
  final _dio = ApiService.dio;

  Future<BasicResponse> updateProfile(UpdateProfileRequest request) async {
    final response = await _dio.patch(
      ApiConstants.profile,
      data: request.toJson(),
    );
    return BasicResponse.fromJson(response.data);
  }

  Future<PassengersResponse> passengers() async {
    final response = await _dio.get(ApiConstants.passengers);
    return PassengersResponse.fromJson(response.data);
  }

  Future<BasicResponse> savePassenger(SavePassengerRequest request) async {
    final response = await _dio.post(
      ApiConstants.passengers,
      data: request.toJson(),
    );
    return BasicResponse.fromJson(response.data);
  }

  Future<BasicResponse> deletePassenger(String id) async {
    final response = await _dio.delete(
      '${ApiConstants.passengers}/${Uri.encodeComponent(id)}',
    );
    return BasicResponse.fromJson(response.data);
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(),
);
