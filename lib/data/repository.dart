import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../services/api_service.dart';
import '../services/network_exceptions.dart';
import 'models.dart';

/// Every B2C endpoint the app uses. Failures are thrown as [ApiException].
class TwoPayRepository {
  final Dio _dio;
  const TwoPayRepository(this._dio);

  /// Sends a request and unwraps the `{success, data}` envelope.
  Future<dynamic> _send(String method, String path, {Object? body, Json? query}) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
      final envelope = response.data;
      if (envelope is Map && envelope['success'] == true) return envelope['data'];
      throw const ApiException('Unexpected response from the server');
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<dynamic> _get(String path, [Json? query]) => _send('GET', path, query: query);
  Future<dynamic> _post(String path, [Object? body]) => _send('POST', path, body: body);

  Future<List<T>> _list<T>(String path, T Function(Json) parse, [Json? query]) async =>
      [for (final e in await _get(path, query) as List) parse((e as Map).cast<String, dynamic>())];

  Future<T> _one<T>(Future<dynamic> call, T Function(Json) parse) async =>
      parse((await call as Map).cast<String, dynamic>());

  static String _id(String value) => Uri.encodeComponent(value);

  // --- Auth and profile ---

  Future<OtpRequest> sendOtp(String mobile) => _one(
    _post(ApiConstants.sendOtp, {'countryCode': '+91', 'mobile': mobile, 'acceptedTerms': true}),
    OtpRequest.fromJson,
  );

  Future<OtpRequest> resendOtp(OtpRequest previous) async {
    final data = await _post(ApiConstants.resendOtp, {'requestId': previous.requestId}) as Map?;
    return OtpRequest.fromJson({'requestId': previous.requestId, ...?data?.cast<String, dynamic>()});
  }

  /// Signs in and stores the session tokens.
  Future<({User user, bool isNew})> verifyOtp(String requestId, String otp) async {
    final data = await _post(ApiConstants.verifyOtp, {'requestId': requestId, 'otp': otp}) as Map;
    await ApiService.saveTokens(data);
    return (
      user: User.fromJson((data['user'] as Map).cast<String, dynamic>()),
      isNew: data['isNewCustomer'] == true,
    );
  }

  Future<User> me() => _one(_get(ApiConstants.me), User.fromJson);

  Future<void> updateProfile({required String firstName, required String lastName, String email = ''}) =>
      _send('PATCH', ApiConstants.profile, body: {
        'firstName': firstName,
        'lastName': lastName,
        if (email.isNotEmpty) 'email': email,
      });

  Future<void> logout(String refreshToken) => _post(ApiConstants.logout, {'refreshToken': refreshToken});

  // --- Flights ---

  Future<List<Airport>> airports([String q = '']) =>
      _list(ApiConstants.airports, Airport.fromJson, {if (q.isNotEmpty) 'q': q});

  Future<List<FlightOffer>> searchFlights({
    required String from,
    required String to,
    required String date,
    int adults = 1,
    int children = 0,
    int infants = 0,
  }) => _list(ApiConstants.flightSearch, FlightOffer.fromJson, {
    'from': from,
    'to': to,
    'date': date,
    'adults': adults,
    'children': children,
    'infants': infants,
  });

  Future<FlightOffer> fare(String quoteId) =>
      _one(_get('${ApiConstants.flightFares}/${_id(quoteId)}'), FlightOffer.fromJson);

  Future<List<Seat>> flightSeats(String quoteId) =>
      _list('${ApiConstants.flightSeats}/${_id(quoteId)}', Seat.fromJson);

  /// Returns the id of an order awaiting payment.
  Future<String> bookFlight({
    required String quoteId,
    required List<Traveller> travellers,
    required Contact contact,
    String offerCode = '',
  }) => _orderId(ApiConstants.flightBookings, {
    'quoteId': quoteId,
    'travellers': [for (final t in travellers) t.toJson()],
    'contact': contact.toJson(),
    if (offerCode.isNotEmpty) 'offerCode': offerCode,
  });

  Future<String> _orderId(String path, Json body) async => '${(await _post(path, body) as Map)['id']}';

  // --- Buses ---

  Future<List<String>> busCities([String q = '']) async => [
    for (final c in await _get(ApiConstants.busCities, {if (q.isNotEmpty) 'q': q}) as List) '$c',
  ];

  Future<List<BusOffer>> searchBuses({required String from, required String to, required String date}) =>
      _list(ApiConstants.busSearch, BusOffer.fromJson, {'from': from, 'to': to, 'date': date});

  Future<List<Seat>> busSeats(String quoteId) =>
      _list('${ApiConstants.busSeats}/${_id(quoteId)}', Seat.fromJson);

  Future<String> bookBus({
    required String quoteId,
    required String boardingPoint,
    required String droppingPoint,
    required List<Traveller> passengers,
    required Contact contact,
    String offerCode = '',
  }) => _orderId(ApiConstants.busBookings, {
    'quoteId': quoteId,
    'boardingPoint': boardingPoint,
    'droppingPoint': droppingPoint,
    'passengers': [for (final p in passengers) p.toJson()],
    'contact': contact.toJson(),
    if (offerCode.isNotEmpty) 'offerCode': offerCode,
  });

  // --- Recharge ---

  Future<List<Operator>> operators() => _list(ApiConstants.rechargeOperators, Operator.fromJson);

  Future<List<Plan>> plans(String operatorId) =>
      _list(ApiConstants.rechargePlans, Plan.fromJson, {'operatorId': operatorId});

  Future<String> createRecharge({required String mobile, required String operatorId, required String planId}) =>
      _orderId(ApiConstants.rechargeOrders, {'mobile': mobile, 'operatorId': operatorId, 'planId': planId});

  // --- Bills ---

  Future<List<BillCategory>> billCategories() => _list(ApiConstants.billCategories, BillCategory.fromJson);

  Future<List<BillerSummary>> billers(String category, [String q = '']) =>
      _list(ApiConstants.billers, BillerSummary.fromJson, {'category': category, if (q.isNotEmpty) 'q': q});

  Future<Biller> biller(String id) => _one(_get('${ApiConstants.billers}/${_id(id)}'), Biller.fromJson);

  Future<List<BillerPlan>> billerPlans(String id) =>
      _list('${ApiConstants.billers}/${_id(id)}/plans', BillerPlan.fromJson);

  static Json _billerBody(String billerId, Map<String, String> params) => {
    'billerId': billerId,
    'params': [
      for (final MapEntry(:key, :value) in params.entries) {'name': key, 'value': value},
    ],
  };

  Future<BillQuote> fetchBill(String billerId, Map<String, String> params) =>
      _one(_post(ApiConstants.billFetch, _billerBody(billerId, params)), BillQuote.fromJson);

  Future<String> validateBill(String billerId, Map<String, String> params) async =>
      '${(await _post(ApiConstants.billValidate, _billerBody(billerId, params)) as Map)['validationId']}';

  /// Pay a fetched bill with [quoteId], or directly with the other fields.
  Future<String> createBillOrder({
    required String paymentMode,
    String quoteId = '',
    String validationId = '',
    String billerId = '',
    Map<String, String> params = const {},
    int? amountPaise,
    String planId = '',
    List<String> amountOptions = const [],
  }) => _orderId(ApiConstants.billOrders, {
    if (quoteId.isNotEmpty) 'quoteId': quoteId
    else if (validationId.isNotEmpty) 'validationId': validationId
    else ..._billerBody(billerId, params),
    'paymentMode': paymentMode,
    'amountPaise': ?amountPaise,
    if (planId.isNotEmpty) 'planId': planId,
    if (amountOptions.isNotEmpty) 'amountOptions': amountOptions,
  });

  /// Asks the bill network again about an order that is still processing.
  Future<void> checkBillStatus(String orderId) => _get('${ApiConstants.billOrders}/${_id(orderId)}/status');

  Future<OtpRequest> sendLookupOtp(String mobile) =>
      _one(_post(ApiConstants.billLookupSendOtp, {'mobile': mobile}), OtpRequest.fromJson);

  Future<String> verifyLookupOtp(String requestId, String otp) async =>
      '${(await _post(ApiConstants.billLookupVerifyOtp, {'requestId': requestId, 'otp': otp}) as Map)['lookupToken']}';

  /// Search by [txnRefId], or by mobile and dates with a [lookupToken].
  Future<List<BillTransaction>> billTransactions({
    String txnRefId = '',
    String mobile = '',
    String from = '',
    String to = '',
    String lookupToken = '',
  }) => _list(ApiConstants.billTransactions, BillTransaction.fromJson, {
    if (txnRefId.isNotEmpty) 'txnRefId': txnRefId,
    if (mobile.isNotEmpty) 'mobile': mobile,
    if (from.isNotEmpty) 'from': from,
    if (to.isNotEmpty) 'to': to,
    if (lookupToken.isNotEmpty) 'lookupToken': lookupToken,
  });

  Future<List<String>> complaintDispositions() async =>
      [for (final d in await _get(ApiConstants.complaintDispositions) as List) '$d'];

  Future<String> raiseComplaint({required String txnRefId, required String disposition, required String description}) async =>
      '${(await _post(ApiConstants.complaints, {'txnRefId': txnRefId, 'disposition': disposition, 'description': description}) as Map)['complaintId']}';

  Future<List<Complaint>> complaints() => _list(ApiConstants.complaints, Complaint.fromJson);

  Future<Complaint> trackComplaint(String complaintId) => _one(
    _get('${ApiConstants.complaints}/${_id(complaintId)}', {'complaintType': 'Transaction'}),
    Complaint.fromJson,
  );

  // --- Orders ---

  Future<List<Order>> orders({String type = '', String view = ''}) => _list(ApiConstants.orders, Order.fromJson, {
    'limit': 50,
    if (type.isNotEmpty) 'type': type,
    if (view.isNotEmpty) 'view': view,
  });

  String _order(String id) => '${ApiConstants.orders}/${_id(id)}';

  Future<Order> order(String id) => _one(_get(_order(id)), Order.fromJson);

  Future<List<Offer>> orderOffers(String id) => _list('${_order(id)}/offers', Offer.fromJson);

  Future<void> applyOffer(String id, String code) => _post('${_order(id)}/apply-offer', {'code': code});

  Future<void> removeOffer(String id) => _send('DELETE', '${_order(id)}/offer');

  /// The gateway form to submit, or null when the gateway is not set up.
  Future<({String action, Map<String, String> fields})?> pay(String id) async {
    try {
      final data = await _post('${_order(id)}/pay') as Map;
      return (
        action: '${data['action']}',
        fields: {for (final e in (data['fields'] as Map).entries) '${e.key}': '${e.value}'},
      );
    } on ApiException catch (e) {
      if (e.status == 503) return null;
      rethrow;
    }
  }

  /// Stands in for the gateway on test servers.
  Future<void> testConfirm(String id) => _post('${_order(id)}/test-confirm');

  Future<Cancellation> cancellation(String id) =>
      _one(_get('${_order(id)}/cancellation'), Cancellation.fromJson);

  Future<void> cancel(String id) => _post('${_order(id)}/cancel');

  // --- Saved passengers ---

  Future<List<SavedPassenger>> passengers() => _list(ApiConstants.passengers, SavedPassenger.fromJson);

  Future<void> savePassenger({required String name, required int age, required String gender}) =>
      _post(ApiConstants.passengers, {'name': name, 'age': age, 'gender': gender});

  Future<void> deletePassenger(String id) => _send('DELETE', '${ApiConstants.passengers}/${_id(id)}');

  // --- Offers, support and content ---

  Future<List<Offer>> offers([String service = '']) =>
      _list(ApiConstants.offers, Offer.fromJson, {if (service.isNotEmpty) 'service': service});

  /// Checks a coupon before booking and returns the saving in paise.
  Future<int> previewOffer({required String code, required String quoteId, required int travellers, String service = 'FLIGHT'}) async {
    final data = await _post(ApiConstants.offerPreview, {
      'service': service,
      'code': code,
      'quoteId': quoteId,
      'travellers': travellers,
    }) as Map;
    return (data['discountPaise'] as num?)?.round() ?? 0;
  }

  Future<void> contact({required String name, required String email, required String subject, required String message}) =>
      _post(ApiConstants.contact, {'name': name, 'email': email, 'subject': subject, 'message': message});

  Future<String> raiseTicket(String subject, String message) async =>
      '${(await _post(ApiConstants.tickets, {'subject': subject, 'message': message}) as Map)['id']}';

  Future<List<Ticket>> tickets() => _list(ApiConstants.tickets, Ticket.fromJson);

  Future<Ticket> ticket(String id) => _one(_get('${ApiConstants.tickets}/${_id(id)}'), Ticket.fromJson);

  Future<List<String>> destinations() async => [for (final d in await _get(ApiConstants.destinations) as List) '$d'];

  Future<List<Faq>> faqs() => _list(ApiConstants.faqs, Faq.fromJson);

  /// True when the server and its database are up.
  Future<bool> isReady() async {
    try {
      await _get(ApiConstants.healthLive);
      await _get(ApiConstants.healthReady);
      return true;
    } on ApiException {
      return false;
    }
  }
}
