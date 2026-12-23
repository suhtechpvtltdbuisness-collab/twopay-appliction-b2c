/// Models for the B2C API responses. All money is in paise.
library;

import '../utils/format.dart';

typedef Json = Map<String, dynamic>;

String _s(Object? v) => v == null ? '' : '$v';
int? _i(Object? v) => v is num ? v.round() : int.tryParse(_s(v));
DateTime? _d(Object? v) => DateTime.tryParse(_s(v));
Json _m(Object? v) => v is Map ? v.cast<String, dynamic>() : const {};
List<String> _strings(Object? v) => v is List ? [for (final e in v) '$e'] : const [];

class User {
  final String id, mobile, firstName, lastName, email;
  const User({this.id = '', this.mobile = '', this.firstName = '', this.lastName = '', this.email = ''});

  factory User.fromJson(Json j) => User(
    id: _s(j['id']),
    mobile: _s(j['mobile']),
    firstName: _s(j['firstName']),
    lastName: _s(j['lastName']),
    email: _s(j['email']),
  );

  String get name => '$firstName $lastName'.trim();
}

/// What `send-otp` returns. [devOtp] only exists on development servers.
class OtpRequest {
  final String requestId, devOtp;
  final int resendAfter;
  const OtpRequest(this.requestId, {this.devOtp = '', this.resendAfter = 30});

  factory OtpRequest.fromJson(Json j) => OtpRequest(
    _s(j['requestId']),
    devOtp: _s(j['devOtp']),
    resendAfter: _i(j['resendAfterSeconds']) ?? 30,
  );
}

class Airport {
  final String code, city;
  const Airport(this.code, this.city);
  factory Airport.fromJson(Json j) => Airport(_s(j['code']), _s(j['city']));
}

class FlightOffer {
  final String quoteId, airline, number, from, to, baggage;
  final DateTime departureAt, arrivalAt;

  /// Fare for one adult.
  final int farePaise;

  /// Fare for everyone searched, when the server sends it.
  final int? totalPaise;
  final bool refundable;

  const FlightOffer({
    required this.quoteId,
    required this.airline,
    required this.number,
    required this.from,
    required this.to,
    required this.departureAt,
    required this.arrivalAt,
    required this.farePaise,
    this.totalPaise,
    this.baggage = '',
    this.refundable = false,
  });

  factory FlightOffer.fromJson(Json j) => FlightOffer(
    quoteId: _s(j['quoteId']),
    airline: _s(j['airline']),
    number: _s(j['flightNumber']),
    from: _s(j['from']),
    to: _s(j['to']),
    departureAt: _d(j['departureAt']) ?? DateTime(1970),
    arrivalAt: _d(j['arrivalAt']) ?? DateTime(1970),
    farePaise: _i(j['farePaise']) ?? 0,
    totalPaise: _i(j['totalPaise']),
    baggage: _s(j['baggage']),
    refundable: j['refundable'] == true,
  );
}

/// A flight or bus seat. [farePaise] is the whole price for that traveller.
class Seat {
  final String number;
  final int farePaise;
  final bool available;
  const Seat(this.number, this.farePaise, {this.available = true});

  factory Seat.fromJson(Json j) => Seat(
    _s(j['number']),
    _i(j['farePaise']) ?? 0,
    available: j['available'] != false,
  );
}

class BusOffer {
  final String quoteId, operator, from, to;
  final DateTime departureAt, arrivalAt;
  final int farePaise;
  final List<String> boardingPoints, droppingPoints;

  const BusOffer({
    required this.quoteId,
    required this.operator,
    required this.from,
    required this.to,
    required this.departureAt,
    required this.arrivalAt,
    required this.farePaise,
    required this.boardingPoints,
    required this.droppingPoints,
  });

  factory BusOffer.fromJson(Json j) => BusOffer(
    quoteId: _s(j['quoteId']),
    operator: _s(j['operator']),
    from: _s(j['from']),
    to: _s(j['to']),
    departureAt: _d(j['departureAt']) ?? DateTime(1970),
    arrivalAt: _d(j['arrivalAt']) ?? DateTime(1970),
    farePaise: _i(j['farePaise']) ?? 0,
    boardingPoints: _strings(j['boardingPoints']),
    droppingPoints: _strings(j['droppingPoints']),
  );
}

class Traveller {
  final String name, gender, seat;
  final int? age;
  final DateTime? dob;
  const Traveller({this.name = '', this.gender = '', this.seat = '', this.age, this.dob});

  Traveller copyWith({String? name, String? gender, String? seat, int? age, DateTime? dob}) => Traveller(
    name: name ?? this.name,
    gender: gender ?? this.gender,
    seat: seat ?? this.seat,
    age: age ?? this.age,
    dob: dob ?? this.dob,
  );

  Json toJson() => {
    'name': name.trim(),
    'age': age,
    'gender': gender,
    if (dob != null) 'dob': apiDate(dob!),
    if (seat.isNotEmpty) 'seat': seat,
  };
}

class SavedPassenger {
  final String id, name, gender;
  final int age;
  const SavedPassenger(this.id, this.name, this.age, this.gender);

  factory SavedPassenger.fromJson(Json j) =>
      SavedPassenger(_s(j['id']), _s(j['name']), _i(j['age']) ?? 0, _s(j['gender']));
}

class Contact {
  final String mobile, email;
  const Contact(this.mobile, this.email);
  Json toJson() => {'mobile': mobile, 'email': email};
}

class Operator {
  final String id, name;
  const Operator(this.id, this.name);
  factory Operator.fromJson(Json j) => Operator(_s(j['id']), _s(j['name']));
}

class Plan {
  final String id, validity, description;
  final int amountPaise;
  const Plan(this.id, this.amountPaise, this.validity, this.description);

  factory Plan.fromJson(Json j) =>
      Plan(_s(j['id']), _i(j['amountPaise']) ?? 0, _s(j['validity']), _s(j['description']));
}

class BillerSummary {
  final String id, name, idLabel;
  const BillerSummary(this.id, this.name, this.idLabel);
  factory BillerSummary.fromJson(Json j) => BillerSummary(_s(j['id']), _s(j['name']), _s(j['idLabel']));
}

class BillCategory {
  final String id, name;
  final List<BillerSummary> billers;
  const BillCategory(this.id, this.name, this.billers);

  factory BillCategory.fromJson(Json j) => BillCategory(
    _s(j['id']),
    _s(j['name']),
    [for (final b in j['billers'] as List? ?? const []) BillerSummary.fromJson(_m(b))],
  );
}

class BillerInput {
  final String name, type, pattern;
  final bool optional;
  final int minLength, maxLength;
  final List<String> options;

  const BillerInput({
    required this.name,
    this.type = '',
    this.pattern = '',
    this.optional = false,
    this.minLength = 0,
    this.maxLength = 0,
    this.options = const [],
  });

  factory BillerInput.fromJson(Json j) => BillerInput(
    name: _s(j['name']),
    type: _s(j['type']),
    pattern: _s(j['pattern']),
    optional: j['optional'] == true,
    minLength: _i(j['minLength']) ?? 0,
    maxLength: _i(j['maxLength']) ?? 0,
    options: _strings(j['options']),
  );

  /// Why [value] is not acceptable, or null when it is.
  String? check(String value) {
    if (value.isEmpty) return optional ? null : 'Enter $name';
    if (value.length < minLength || (maxLength > 0 && value.length > maxLength)) {
      return '$name must be $minLength to $maxLength characters';
    }
    if (pattern.isNotEmpty) {
      try {
        if (!RegExp(pattern).hasMatch(value)) return '$name is not in the right format';
      } on FormatException {
        // The server still validates a pattern Dart cannot read.
      }
    }
    return null;
  }
}

class PaymentMode {
  final String name;

  /// 0 means no limit.
  final int minPaise, maxPaise;
  const PaymentMode(this.name, [this.minPaise = 0, this.maxPaise = 0]);

  factory PaymentMode.fromJson(Json j) =>
      PaymentMode(_s(j['name']), _i(j['minPaise']) ?? 0, _i(j['maxPaise']) ?? 0);

  bool allows(int paise) => paise >= minPaise && (maxPaise == 0 || paise <= maxPaise);
}

class Biller {
  final String id, name, categoryName, fetchRequirement, validationRequirement, exactness;
  final bool quickPay, hasPlans;
  final List<BillerInput> inputs;
  final List<PaymentMode> paymentModes;

  const Biller({
    required this.id,
    required this.name,
    this.categoryName = '',
    this.fetchRequirement = '',
    this.validationRequirement = '',
    this.exactness = '',
    this.quickPay = false,
    this.hasPlans = false,
    this.inputs = const [],
    this.paymentModes = const [],
  });

  factory Biller.fromJson(Json j) => Biller(
    id: _s(j['id']),
    name: _s(j['name']),
    categoryName: _s(j['categoryName']),
    fetchRequirement: _s(j['fetchRequirement']),
    validationRequirement: _s(j['validationRequirement']),
    exactness: _s(j['exactness']),
    quickPay: j['quickPay'] == true,
    hasPlans: j['hasPlans'] == true,
    inputs: [for (final e in j['inputs'] as List? ?? const []) BillerInput.fromJson(_m(e))],
    paymentModes: [for (final e in j['paymentModes'] as List? ?? const []) PaymentMode.fromJson(_m(e))],
  );

  bool get canFetch => fetchRequirement == 'MANDATORY' || fetchRequirement == 'OPTIONAL';
  bool get mustValidate => validationRequirement == 'MANDATORY';
}

class BillerPlan {
  final String id, description;
  final int amountPaise;
  const BillerPlan(this.id, this.description, this.amountPaise);

  factory BillerPlan.fromJson(Json j) =>
      BillerPlan(_s(j['id']), _s(j['description']), _i(j['amountPaise']) ?? 0);
}

class AmountOption {
  /// `REPLACE` pays this instead of the bill amount, `ADD` pays it on top.
  final String name, kind;
  final int amountPaise;
  const AmountOption(this.name, this.kind, this.amountPaise);

  factory AmountOption.fromJson(Json j) =>
      AmountOption(_s(j['name']), _s(j['kind']), _i(j['amountPaise']) ?? 0);
}

class BillQuote {
  final String quoteId, customerName, consumerNumber, billDate, billPeriod, billNumber, dueDate;
  final int amountPaise, convenienceFeePaise;
  final List<AmountOption> amountOptions;

  const BillQuote({
    required this.quoteId,
    required this.amountPaise,
    this.convenienceFeePaise = 0,
    this.customerName = '',
    this.consumerNumber = '',
    this.billDate = '',
    this.billPeriod = '',
    this.billNumber = '',
    this.dueDate = '',
    this.amountOptions = const [],
  });

  factory BillQuote.fromJson(Json j) => BillQuote(
    quoteId: _s(j['quoteId']),
    amountPaise: _i(j['amountPaise']) ?? 0,
    convenienceFeePaise: _i(j['convenienceFeePaise']) ?? 0,
    customerName: _s(j['customerName']),
    consumerNumber: _s(j['consumerNumber']),
    billDate: _s(j['billDate']),
    billPeriod: _s(j['billPeriod']),
    billNumber: _s(j['billNumber']),
    dueDate: _s(j['dueDate']),
    amountOptions: [for (final e in j['amountOptions'] as List? ?? const []) AmountOption.fromJson(_m(e))],
  );
}

enum OrderType { flight, bus, recharge, bill, other }

/// A booking, recharge or bill payment.
class Order {
  final String id, status, title, offerCode, providerReference, refundStatus;
  final OrderType type;
  final int payablePaise, discountPaise;
  final int? amountPaise;
  final DateTime? createdAt, expiresAt;

  /// Set for orders from test suppliers, which can be confirmed without paying.
  final bool isMock;
  final Json details;

  const Order({
    required this.id,
    required this.type,
    required this.status,
    this.title = '',
    this.payablePaise = 0,
    this.amountPaise,
    this.discountPaise = 0,
    this.offerCode = '',
    this.providerReference = '',
    this.refundStatus = '',
    this.createdAt,
    this.expiresAt,
    this.isMock = false,
    this.details = const {},
  });

  factory Order.fromJson(Json j) => Order(
    id: _s(j['id']),
    type: OrderType.values.asNameMap()[_s(j['type']).toLowerCase()] ?? OrderType.other,
    status: _s(j['status']),
    title: _s(j['title']),
    payablePaise: _i(j['payablePaise']) ?? _i(j['totalPaise']) ?? _i(j['amountPaise']) ?? 0,
    amountPaise: _i(j['amountPaise']),
    discountPaise: _i(j['discountPaise']) ?? 0,
    offerCode: _s(j['offerCode']),
    providerReference: _s(j['providerReference']),
    refundStatus: _s(j['refundStatus']),
    createdAt: _d(j['createdAt']),
    expiresAt: _d(j['expiresAt']),
    isMock: j['isMock'] == true,
    details: _m(j['details']),
  );

  bool get isJourney => type == OrderType.flight || type == OrderType.bus;
  bool get isExpired => status == 'PENDING_PAYMENT' && expiresAt != null && !expiresAt!.isAfter(DateTime.now());
  bool get canPay => status == 'PENDING_PAYMENT' && !isExpired;
  String get statusLabel => isExpired ? 'Expired' : sentence(status);
  bool get hasRefund => refundStatus.isNotEmpty && refundStatus != 'NONE';

  String get label => title.isNotEmpty
      ? title
      : switch (type) {
          _ when details['category'] == 'mobile-prepaid' => 'Mobile recharge',
          OrderType.flight => 'Flight booking',
          OrderType.bus => 'Bus booking',
          OrderType.recharge => 'Mobile recharge',
          OrderType.bill => 'Bill payment',
          OrderType.other => 'Order',
        };

  /// The details worth showing, whatever the order type sends.
  List<({String label, String value})> get summary {
    const labels = {
      'airline': 'AIRLINE',
      'flightNumber': 'FLIGHT',
      'operator': 'OPERATOR',
      'from': 'FROM',
      'to': 'TO',
      'departureAt': 'DEPARTURE',
      'arrivalAt': 'ARRIVAL',
      'boardingPoint': 'BOARDING POINT',
      'droppingPoint': 'DROPPING POINT',
      'mobile': 'MOBILE NUMBER',
      'operatorName': 'OPERATOR',
      'planDescription': 'PLAN',
      'biller': 'BILLER',
      'consumerNumber': 'CUSTOMER NUMBER',
      'customerName': 'CUSTOMER NAME',
      'billNumber': 'BILL NUMBER',
      'paymentMode': 'PAYMENT MODE',
    };
    final rows = <({String label, String value})>[];
    for (final MapEntry(:key, :value) in labels.entries) {
      final v = details[key];
      if (v == null || v is Map || v is List || '$v'.isEmpty) continue;
      final time = key.endsWith('At') ? _d(v) : null;
      rows.add((label: value, value: time == null ? '$v' : '${shortDate(ist(time))} · ${clock(time)}'));
    }
    final fee = _i(details['convenienceFeePaise']);
    if (fee != null) rows.add((label: 'CONVENIENCE FEE (CCF)', value: money(fee)));
    final people = details['travellers'] ?? details['passengers'];
    if (people is List) {
      for (final p in people) {
        final m = _m(p);
        final seat = _s(m['seat']);
        rows.add((label: 'PASSENGER', value: '${_s(m['name'])}${seat.isEmpty ? '' : ' · Seat $seat'}'));
      }
    }
    return rows;
  }
}

class Cancellation {
  final int? chargePaise, refundPaise;
  const Cancellation(this.chargePaise, this.refundPaise);
  factory Cancellation.fromJson(Json j) => Cancellation(_i(j['chargePaise']), _i(j['refundPaise']));
}

class Offer {
  final String code, title, service;
  final int? discountPaise;
  final bool applicable;
  const Offer(this.code, this.title, {this.service = '', this.discountPaise, this.applicable = true});

  factory Offer.fromJson(Json j) => Offer(
    _s(j['code']),
    _s(j['title']),
    service: _s(j['service']),
    discountPaise: _i(j['discountPaise']),
    applicable: j['applicable'] != false,
  );
}

class Ticket {
  final String id, subject, status, message;
  final DateTime? createdAt;
  final List<String> replies;
  const Ticket(this.id, this.subject, this.status, this.message, this.createdAt, this.replies);

  factory Ticket.fromJson(Json j) => Ticket(
    _s(j['id']),
    _s(j['subject']),
    _s(j['status']),
    _s(j['message']),
    _d(j['createdAt']),
    [
      for (final r in (j['replies'] ?? j['messages']) as List? ?? const [])
        r is Map ? _s(r['message'] ?? r['body']) : '$r',
    ],
  );
}

class Faq {
  final String question, answer;
  const Faq(this.question, this.answer);
  factory Faq.fromJson(Json j) => Faq(_s(j['question']), _s(j['answer']));
}

class Complaint {
  final String complaintId, status, disposition, assignedTo, txnRefId;
  const Complaint({
    required this.complaintId,
    this.status = '',
    this.disposition = '',
    this.assignedTo = '',
    this.txnRefId = '',
  });

  factory Complaint.fromJson(Json j) => Complaint(
    complaintId: _s(j['complaintId']),
    status: _s(j['status']),
    disposition: _s(j['disposition']),
    assignedTo: _s(j['assignedTo']),
    txnRefId: _s(j['txnRefId']),
  );
}

class BillTransaction {
  final String txnRefId, status, biller;
  final int? amountPaise;
  const BillTransaction(this.txnRefId, this.status, this.biller, this.amountPaise);

  factory BillTransaction.fromJson(Json j) => BillTransaction(
    _s(j['txnRefId']),
    _s(j['status']),
    _s(j['billerName'] ?? j['biller']),
    _i(j['payablePaise'] ?? j['amountPaise']),
  );
}

/// A bill payment ready for the customer to pick a payment mode. It is paid
/// from a fetched [quoteId], a [validationId], or the biller's [params].
class BillDraft {
  final Biller biller;
  final String quoteId, validationId, planId;
  final Map<String, String> params;

  /// The bill amount shown to the customer.
  final int payPaise, feePaise;

  /// The amount to send, only when the customer chose it.
  final int? amountPaise;
  final List<String> amountOptions;

  const BillDraft({
    required this.biller,
    required this.payPaise,
    this.feePaise = 0,
    this.quoteId = '',
    this.validationId = '',
    this.planId = '',
    this.params = const {},
    this.amountPaise,
    this.amountOptions = const [],
  });
}
