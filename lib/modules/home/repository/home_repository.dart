import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/api_constants.dart';
import '../../../core/responses/offers_response.dart';
import '../models/responses/destinations_response.dart';
import '../../../services/api_service.dart';
import '../../../services/network_exceptions.dart';

class HomeRepository {
  final _dio = ApiService.dio;

  Future<OffersResponse> offers([String service = '']) async {
    final response = await _dio.get(
      ApiConstants.offers,
      queryParameters: {if (service.isNotEmpty) 'service': service},
    );
    return OffersResponse.fromJson(response.data);
  }

  Future<DestinationsResponse> destinations() async {
    final response = await _dio.get(ApiConstants.destinations);
    return DestinationsResponse.fromJson(response.data);
  }

  /// True when the server and its database are up.
  Future<bool> isReady() async {
    try {
      await _dio.get(ApiConstants.healthLive);
      await _dio.get(ApiConstants.healthReady);
      return true;
    } on NetworkException {
      return false;
    }
  }
}

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepository(),
);
