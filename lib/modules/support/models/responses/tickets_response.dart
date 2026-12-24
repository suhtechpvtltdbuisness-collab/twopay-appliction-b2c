import '../../../../core/models/json.dart';
import '../ticket.dart';

class TicketsResponse {
  final List<Ticket> data;
  const TicketsResponse(this.data);

  factory TicketsResponse.fromJson(Json json) => TicketsResponse([
    for (final e in json['data'] as List) Ticket.fromJson(asJson(e)),
  ]);
}
