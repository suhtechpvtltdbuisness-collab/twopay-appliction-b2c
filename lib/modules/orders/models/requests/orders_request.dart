import '../../../../core/models/json.dart';

class OrdersRequest {
  final String type, view;
  const OrdersRequest({this.type = '', this.view = ''});

  Json toJson() => {
    'limit': 50,
    if (type.isNotEmpty) 'type': type,
    if (view.isNotEmpty) 'view': view,
  };
}
