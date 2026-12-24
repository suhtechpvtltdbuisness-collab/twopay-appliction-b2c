import '../../../../core/models/json.dart';

class RaiseTicketResponse {
  final String ticketId;
  const RaiseTicketResponse(this.ticketId);

  factory RaiseTicketResponse.fromJson(Json json) =>
      RaiseTicketResponse(asString(asJson(json['data'])['id']));
}
