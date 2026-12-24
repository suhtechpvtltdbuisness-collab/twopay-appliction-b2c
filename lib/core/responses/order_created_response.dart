import '../models/json.dart';

/// An order awaiting payment.
class OrderCreatedResponse {
  final String orderId;
  const OrderCreatedResponse(this.orderId);

  factory OrderCreatedResponse.fromJson(Json json) =>
      OrderCreatedResponse(asString(asJson(json['data'])['id']));
}
