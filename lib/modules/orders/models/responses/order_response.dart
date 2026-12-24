import '../../../../core/models/json.dart';
import '../order.dart';

class OrderResponse {
  final Order data;
  const OrderResponse(this.data);

  factory OrderResponse.fromJson(Json json) =>
      OrderResponse(Order.fromJson(asJson(json['data'])));
}
