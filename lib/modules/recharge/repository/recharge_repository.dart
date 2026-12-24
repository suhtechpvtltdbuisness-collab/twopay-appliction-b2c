import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/api_constants.dart';
import '../../../core/responses/order_created_response.dart';
import '../models/requests/create_recharge_request.dart';
import '../models/responses/operators_response.dart';
import '../models/responses/plans_response.dart';
import '../../../services/api_service.dart';

class RechargeRepository {
  final _dio = ApiService.dio;

  Future<OperatorsResponse> operators() async {
    final response = await _dio.get(ApiConstants.rechargeOperators);
    return OperatorsResponse.fromJson(response.data);
  }

  Future<PlansResponse> plans(String operatorId) async {
    final response = await _dio.get(
      ApiConstants.rechargePlans,
      queryParameters: {'operatorId': operatorId},
    );
    return PlansResponse.fromJson(response.data);
  }

  Future<OrderCreatedResponse> createRecharge(
    CreateRechargeRequest request,
  ) async {
    final response = await _dio.post(
      ApiConstants.rechargeOrders,
      data: request.toJson(),
    );
    return OrderCreatedResponse.fromJson(response.data);
  }
}

final rechargeRepositoryProvider = Provider<RechargeRepository>(
  (ref) => RechargeRepository(),
);
