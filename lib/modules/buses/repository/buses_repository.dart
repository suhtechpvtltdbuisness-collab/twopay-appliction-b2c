import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/api_constants.dart';
import '../../../core/responses/order_created_response.dart';
import '../../../core/responses/seats_response.dart';
import '../models/requests/book_bus_request.dart';
import '../models/requests/bus_search_request.dart';
import '../models/responses/bus_cities_response.dart';
import '../models/responses/bus_search_response.dart';
import '../../../services/api_service.dart';

class BusesRepository {
  final _dio = ApiService.dio;

  Future<BusCitiesResponse> busCities([String q = '']) async {
    final response = await _dio.get(
      ApiConstants.busCities,
      queryParameters: {if (q.isNotEmpty) 'q': q},
    );
    return BusCitiesResponse.fromJson(response.data);
  }

  Future<BusSearchResponse> searchBuses(BusSearchRequest request) async {
    final response = await _dio.get(
      ApiConstants.busSearch,
      queryParameters: request.toJson(),
    );
    return BusSearchResponse.fromJson(response.data);
  }

  Future<SeatsResponse> busSeats(String quoteId) async {
    final response = await _dio.get(
      '${ApiConstants.busSeats}/${Uri.encodeComponent(quoteId)}',
    );
    return SeatsResponse.fromJson(response.data);
  }

  Future<OrderCreatedResponse> bookBus(BookBusRequest request) async {
    final response = await _dio.post(
      ApiConstants.busBookings,
      data: request.toJson(),
    );
    return OrderCreatedResponse.fromJson(response.data);
  }
}

final busesRepositoryProvider = Provider<BusesRepository>(
  (ref) => BusesRepository(),
);
