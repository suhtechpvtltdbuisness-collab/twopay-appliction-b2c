import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/api_constants.dart';
import '../../../core/responses/basic_response.dart';
import '../models/requests/contact_request.dart';
import '../models/requests/raise_ticket_request.dart';
import '../models/responses/faqs_response.dart';
import '../models/responses/raise_ticket_response.dart';
import '../models/responses/ticket_response.dart';
import '../models/responses/tickets_response.dart';
import '../../../services/api_service.dart';

class SupportRepository {
  final _dio = ApiService.dio;

  Future<BasicResponse> contact(ContactRequest request) async {
    final response = await _dio.post(
      ApiConstants.contact,
      data: request.toJson(),
    );
    return BasicResponse.fromJson(response.data);
  }

  Future<RaiseTicketResponse> raiseTicket(RaiseTicketRequest request) async {
    final response = await _dio.post(
      ApiConstants.tickets,
      data: request.toJson(),
    );
    return RaiseTicketResponse.fromJson(response.data);
  }

  Future<TicketsResponse> tickets() async {
    final response = await _dio.get(ApiConstants.tickets);
    return TicketsResponse.fromJson(response.data);
  }

  Future<TicketResponse> ticket(String id) async {
    final response = await _dio.get(
      '${ApiConstants.tickets}/${Uri.encodeComponent(id)}',
    );
    return TicketResponse.fromJson(response.data);
  }

  Future<FaqsResponse> faqs() async {
    final response = await _dio.get(ApiConstants.faqs);
    return FaqsResponse.fromJson(response.data);
  }
}

final supportRepositoryProvider = Provider<SupportRepository>(
  (ref) => SupportRepository(),
);
