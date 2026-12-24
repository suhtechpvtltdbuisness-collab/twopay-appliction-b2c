import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/api_constants.dart';
import '../../../core/responses/basic_response.dart';
import '../../../core/responses/offers_response.dart';
import '../models/requests/apply_offer_request.dart';
import '../models/requests/orders_request.dart';
import '../models/responses/cancellation_response.dart';
import '../models/responses/order_response.dart';
import '../models/responses/orders_response.dart';
import '../models/responses/payment_form_response.dart';
import '../../../services/api_service.dart';
import '../../../services/network_exceptions.dart';

class OrdersRepository {
  final _dio = ApiService.dio;

  Future<OrdersResponse> orders([
    OrdersRequest request = const OrdersRequest(),
  ]) async {
    final response = await _dio.get(
      ApiConstants.orders,
      queryParameters: request.toJson(),
    );
    return OrdersResponse.fromJson(response.data);
  }

  Future<OrderResponse> order(String id) async {
    final response = await _dio.get(
      '${ApiConstants.orders}/${Uri.encodeComponent(id)}',
    );
    return OrderResponse.fromJson(response.data);
  }

  Future<OffersResponse> orderOffers(String id) async {
    final response = await _dio.get(
      '${ApiConstants.orders}/${Uri.encodeComponent(id)}/offers',
    );
    return OffersResponse.fromJson(response.data);
  }

  Future<BasicResponse> applyOffer(String id, ApplyOfferRequest request) async {
    final response = await _dio.post(
      '${ApiConstants.orders}/${Uri.encodeComponent(id)}/apply-offer',
      data: request.toJson(),
    );
    return BasicResponse.fromJson(response.data);
  }

  Future<BasicResponse> removeOffer(String id) async {
    final response = await _dio.delete(
      '${ApiConstants.orders}/${Uri.encodeComponent(id)}/offer',
    );
    return BasicResponse.fromJson(response.data);
  }

  /// Null when the gateway is not set up.
  Future<PaymentFormResponse?> pay(String id) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.orders}/${Uri.encodeComponent(id)}/pay',
      );
      return PaymentFormResponse.fromJson(response.data);
    } on NetworkException catch (e) {
      if (e.status == 503) return null;
      rethrow;
    }
  }

  /// Stands in for the gateway on test servers.
  Future<BasicResponse> testConfirm(String id) async {
    final response = await _dio.post(
      '${ApiConstants.orders}/${Uri.encodeComponent(id)}/test-confirm',
    );
    return BasicResponse.fromJson(response.data);
  }

  Future<CancellationResponse> cancellation(String id) async {
    final response = await _dio.get(
      '${ApiConstants.orders}/${Uri.encodeComponent(id)}/cancellation',
    );
    return CancellationResponse.fromJson(response.data);
  }

  Future<BasicResponse> cancel(String id) async {
    final response = await _dio.post(
      '${ApiConstants.orders}/${Uri.encodeComponent(id)}/cancel',
    );
    return BasicResponse.fromJson(response.data);
  }
}

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OrdersRepository(),
);
