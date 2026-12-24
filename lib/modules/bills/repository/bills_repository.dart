import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/api_constants.dart';
import '../../../core/responses/basic_response.dart';
import '../../../core/responses/order_created_response.dart';
import '../../../core/responses/otp_response.dart';
import '../models/requests/bill_params_request.dart';
import '../models/requests/bill_transactions_request.dart';
import '../models/requests/create_bill_order_request.dart';
import '../models/requests/lookup_otp_request.dart';
import '../models/requests/raise_complaint_request.dart';
import '../models/requests/verify_lookup_otp_request.dart';
import '../models/responses/bill_categories_response.dart';
import '../models/responses/bill_transactions_response.dart';
import '../models/responses/biller_plans_response.dart';
import '../models/responses/biller_response.dart';
import '../models/responses/billers_response.dart';
import '../models/responses/complaint_dispositions_response.dart';
import '../models/responses/complaint_response.dart';
import '../models/responses/complaints_response.dart';
import '../models/responses/fetch_bill_response.dart';
import '../models/responses/raise_complaint_response.dart';
import '../models/responses/validate_bill_response.dart';
import '../models/responses/verify_lookup_otp_response.dart';
import '../../../services/api_service.dart';

class BillsRepository {
  final _dio = ApiService.dio;

  Future<BillCategoriesResponse> billCategories() async {
    final response = await _dio.get(ApiConstants.billCategories);
    return BillCategoriesResponse.fromJson(response.data);
  }

  Future<BillersResponse> billers(String category, [String q = '']) async {
    final response = await _dio.get(
      ApiConstants.billers,
      queryParameters: {'category': category, if (q.isNotEmpty) 'q': q},
    );
    return BillersResponse.fromJson(response.data);
  }

  Future<BillerResponse> biller(String id) async {
    final response = await _dio.get(
      '${ApiConstants.billers}/${Uri.encodeComponent(id)}',
    );
    return BillerResponse.fromJson(response.data);
  }

  Future<BillerPlansResponse> billerPlans(String id) async {
    final response = await _dio.get(
      '${ApiConstants.billers}/${Uri.encodeComponent(id)}/plans',
    );
    return BillerPlansResponse.fromJson(response.data);
  }

  Future<FetchBillResponse> fetchBill(BillParamsRequest request) async {
    final response = await _dio.post(
      ApiConstants.billFetch,
      data: request.toJson(),
    );
    return FetchBillResponse.fromJson(response.data);
  }

  Future<ValidateBillResponse> validateBill(BillParamsRequest request) async {
    final response = await _dio.post(
      ApiConstants.billValidate,
      data: request.toJson(),
    );
    return ValidateBillResponse.fromJson(response.data);
  }

  Future<OrderCreatedResponse> createBillOrder(
    CreateBillOrderRequest request,
  ) async {
    final response = await _dio.post(
      ApiConstants.billOrders,
      data: request.toJson(),
    );
    return OrderCreatedResponse.fromJson(response.data);
  }

  /// Asks the bill network again about an order that is still processing.
  Future<BasicResponse> checkBillStatus(String id) async {
    final response = await _dio.get(
      '${ApiConstants.billOrders}/${Uri.encodeComponent(id)}/status',
    );
    return BasicResponse.fromJson(response.data);
  }

  Future<OtpResponse> sendLookupOtp(LookupOtpRequest request) async {
    final response = await _dio.post(
      ApiConstants.billLookupSendOtp,
      data: request.toJson(),
    );
    return OtpResponse.fromJson(response.data);
  }

  Future<VerifyLookupOtpResponse> verifyLookupOtp(
    VerifyLookupOtpRequest request,
  ) async {
    final response = await _dio.post(
      ApiConstants.billLookupVerifyOtp,
      data: request.toJson(),
    );
    return VerifyLookupOtpResponse.fromJson(response.data);
  }

  Future<BillTransactionsResponse> billTransactions(
    BillTransactionsRequest request,
  ) async {
    final response = await _dio.get(
      ApiConstants.billTransactions,
      queryParameters: request.toJson(),
    );
    return BillTransactionsResponse.fromJson(response.data);
  }

  Future<ComplaintDispositionsResponse> complaintDispositions() async {
    final response = await _dio.get(ApiConstants.complaintDispositions);
    return ComplaintDispositionsResponse.fromJson(response.data);
  }

  Future<RaiseComplaintResponse> raiseComplaint(
    RaiseComplaintRequest request,
  ) async {
    final response = await _dio.post(
      ApiConstants.complaints,
      data: request.toJson(),
    );
    return RaiseComplaintResponse.fromJson(response.data);
  }

  Future<ComplaintsResponse> complaints() async {
    final response = await _dio.get(ApiConstants.complaints);
    return ComplaintsResponse.fromJson(response.data);
  }

  Future<ComplaintResponse> trackComplaint(String complaintId) async {
    final response = await _dio.get(
      '${ApiConstants.complaints}/${Uri.encodeComponent(complaintId)}',
      queryParameters: {'complaintType': 'Transaction'},
    );
    return ComplaintResponse.fromJson(response.data);
  }
}

final billsRepositoryProvider = Provider<BillsRepository>(
  (ref) => BillsRepository(),
);
