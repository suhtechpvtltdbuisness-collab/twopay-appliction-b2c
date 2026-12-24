import '../../../../core/models/json.dart';
import '../order.dart';

class OrdersResponse {
  final List<Order> data;
  const OrdersResponse(this.data);

  factory OrdersResponse.fromJson(Json json) => OrdersResponse([
    for (final e in json['data'] as List) Order.fromJson(asJson(e)),
  ]);
}
