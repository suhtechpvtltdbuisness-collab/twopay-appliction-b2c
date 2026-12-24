import '../../../core/models/json.dart';
import '../../../utils/format.dart';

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
    id: asString(j['id']),
    type:
        OrderType.values.asNameMap()[asString(j['type']).toLowerCase()] ??
        OrderType.other,
    status: asString(j['status']),
    title: asString(j['title']),
    payablePaise:
        asInt(j['payablePaise']) ??
        asInt(j['totalPaise']) ??
        asInt(j['amountPaise']) ??
        0,
    amountPaise: asInt(j['amountPaise']),
    discountPaise: asInt(j['discountPaise']) ?? 0,
    offerCode: asString(j['offerCode']),
    providerReference: asString(j['providerReference']),
    refundStatus: asString(j['refundStatus']),
    createdAt: asDate(j['createdAt']),
    expiresAt: asDate(j['expiresAt']),
    isMock: j['isMock'] == true,
    details: asJson(j['details']),
  );

  bool get isJourney => type == OrderType.flight || type == OrderType.bus;
  bool get isExpired =>
      status == 'PENDING_PAYMENT' &&
      expiresAt != null &&
      !expiresAt!.isAfter(DateTime.now());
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
      final time = key.endsWith('At') ? asDate(v) : null;
      rows.add((
        label: value,
        value: time == null ? '$v' : '${shortDate(ist(time))} · ${clock(time)}',
      ));
    }
    final fee = asInt(details['convenienceFeePaise']);
    if (fee != null) {
      rows.add((label: 'CONVENIENCE FEE (CCF)', value: money(fee)));
    }
    final people = details['travellers'] ?? details['passengers'];
    if (people is List) {
      for (final p in people) {
        final m = asJson(p);
        final seat = asString(m['seat']);
        rows.add((
          label: 'PASSENGER',
          value: '${asString(m['name'])}${seat.isEmpty ? '' : ' · Seat $seat'}',
        ));
      }
    }
    return rows;
  }
}
