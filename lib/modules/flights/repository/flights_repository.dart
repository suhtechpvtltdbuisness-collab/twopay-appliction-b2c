import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/api_constants.dart';
import '../../../core/responses/order_created_response.dart';
import '../../../core/responses/seats_response.dart';
import '../models/requests/book_flight_request.dart';
import '../models/requests/flight_search_request.dart';
import '../models/requests/offer_preview_request.dart';
import '../models/responses/airports_response.dart';
import '../models/responses/fare_response.dart';
import '../models/responses/flight_search_response.dart';
import '../models/responses/offer_preview_response.dart';
import '../../../services/api_service.dart';

class FlightsRepository {
  final _dio = ApiService.dio;

  Future<AirportsResponse> airports([String q = '']) async {
    final response = await _dio.get(
      ApiConstants.airports,
      queryParameters: {if (q.isNotEmpty) 'q': q},
    );
    return AirportsResponse.fromJson(response.data);
  }

  Future<FlightSearchResponse> searchFlights(
    FlightSearchRequest request,
  ) async {
    final response = await _dio.get(
      ApiConstants.flightSearch,
      queryParameters: request.toJson(),
    );
    return FlightSearchResponse.fromJson(response.data);
  }

  Future<FareResponse> fare(String quoteId) async {
    final response = await _dio.get(
      '${ApiConstants.flightFares}/${Uri.encodeComponent(quoteId)}',
    );
    return FareResponse.fromJson(response.data);
  }

  Future<SeatsResponse> flightSeats(String quoteId) async {
    final response = await _dio.get(
      '${ApiConstants.flightSeats}/${Uri.encodeComponent(quoteId)}',
    );
    return SeatsResponse.fromJson(response.data);
  }

  Future<OrderCreatedResponse> bookFlight(BookFlightRequest request) async {
    final response = await _dio.post(
      ApiConstants.flightBookings,
      data: request.toJson(),
    );
    return OrderCreatedResponse.fromJson(response.data);
  }

  /// Checks a coupon before booking.
  Future<OfferPreviewResponse> previewOffer(OfferPreviewRequest request) async {
    final response = await _dio.post(
      ApiConstants.offerPreview,
      data: request.toJson(),
    );
    return OfferPreviewResponse.fromJson(response.data);
  }
}

final flightsRepositoryProvider = Provider<FlightsRepository>(
  (ref) => FlightsRepository(),
);
