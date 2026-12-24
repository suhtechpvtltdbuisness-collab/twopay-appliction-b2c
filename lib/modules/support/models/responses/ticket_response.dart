import '../../../../core/models/json.dart';
import '../ticket.dart';

class TicketResponse {
  final Ticket data;
  const TicketResponse(this.data);

  factory TicketResponse.fromJson(Json json) =>
      TicketResponse(Ticket.fromJson(asJson(json['data'])));
}
