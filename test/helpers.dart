import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:applications/main.dart';
import 'package:applications/services/api_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pass --dart-define=SHOTS=/some/dir to save a PNG of each visited screen.
const shotsDir = String.fromEnvironment('SHOTS');

typedef Json = Map<String, dynamic>;

/// A request the app sent.
class Call {
  final String method, path;
  final Map<String, dynamic> query;
  final Json body;
  final String? auth;
  Call(this.method, this.path, this.query, this.body, this.auth);
}

/// Answers like the TwoPay B2C API, so the real repository, interceptor and
/// parsing are exercised.
class FakeServer implements HttpClientAdapter {
  final calls = <Call>[];

  /// `METHOD /path` → a handler returning `(status, data or error code)`.
  final overrides = <String, (int, Object?) Function(Call)>{};

  final orders = <String, Json>{};
  final passengers = <Json>[];
  final tickets = <Json>[];
  var _next = 0;
  String accessToken = 'access-1';
  String refreshToken = 'refresh-1';

  Call last(String method, String path) => calls.lastWhere((c) => c.method == method && c.path == path);
  int count(String method, String path) => calls.where((c) => c.method == method && c.path == path).length;

  static const _public = [
    '/b2c/flights/airports', '/b2c/flights/search', '/b2c/flights/fares', '/b2c/flights/seats',
    '/b2c/buses/cities', '/b2c/buses/search', '/b2c/buses/seats', '/b2c/recharge/operators',
    '/b2c/recharge/plans', '/b2c/bills/categories', '/b2c/bills/billers', '/b2c/bills/complaint-dispositions',
    '/b2c/offers', '/b2c/content', '/b2c/contact', '/b2c/auth/', '/health',
  ];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? stream, Future<void>? cancel) async {
    final call = Call(
      o.method,
      o.path,
      o.queryParameters,
      o.data is Map ? (jsonDecode(jsonEncode(o.data)) as Map).cast<String, dynamic>() : const {},
      o.headers['Authorization'] as String?,
    );
    calls.add(call);
    final key = '${call.method} ${call.path}';
    final open = _public.any((p) => call.path.startsWith(p)) && call.path != '/b2c/auth/me' && !call.path.startsWith('/b2c/offers/preview');
    final (status, data) = overrides[key]?.call(call) ??
        (!open && call.auth != 'Bearer $accessToken' ? (401, 'TOKEN_EXPIRED') : _route(call));
    final envelope = status < 300
        ? {'success': true, 'data': data}
        : {'success': false, 'message': '$data', 'error': {'code': '$data', 'details': []}};
    return ResponseBody.fromString(jsonEncode(envelope), status, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }

  Json _order(String type, int paise, [Json details = const {}]) {
    final id = 'order${++_next}';
    return orders[id] = {
      'id': id,
      'type': type,
      'status': 'PENDING_PAYMENT',
      'totalPaise': paise,
      'payablePaise': paise,
      'isMock': true,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'expiresAt': DateTime.now().add(const Duration(minutes: 15)).toUtc().toIso8601String(),
      'details': details,
    };
  }

  static Json _flight(String id, String number, String from, String to, int paise) => {
    'quoteId': id,
    'airline': 'IndiGo',
    'flightNumber': number,
    'from': from,
    'to': to,
    'departureAt': '2030-01-15T06:00:00+05:30',
    'arrivalAt': '2030-01-15T08:00:00+05:30',
    'farePaise': paise,
    'baggage': '15 kg',
    'refundable': true,
  };

  (int, Object?) _route(Call c) {
    final p = c.path.split('/').skip(2).toList(); // drop '' and 'b2c'
    final q = c.query;
    switch ('${c.method} ${c.path}') {
      case 'POST /b2c/auth/send-otp':
        return (200, {'requestId': 'req1', 'resendAfterSeconds': 30});
      case 'POST /b2c/auth/resend-otp':
        return (200, {'resendAfterSeconds': 30});
      case 'POST /b2c/auth/verify-otp':
        if (c.body['otp'] != '123456') return (400, 'INVALID_OTP');
        return (200, {'accessToken': accessToken, 'refreshToken': refreshToken, 'isNewCustomer': true, 'user': {'id': 'u1', 'mobile': '9812345678'}});
      case 'POST /b2c/auth/refresh-token':
        if (c.body['refreshToken'] != refreshToken) return (401, 'SESSION_REVOKED');
        accessToken = 'access-2';
        refreshToken = 'refresh-2';
        return (200, {'accessToken': accessToken, 'refreshToken': refreshToken});
      case 'POST /b2c/auth/logout':
        return (200, null);
      case 'GET /b2c/auth/me':
        return (200, {'id': 'u1', 'mobile': '9812345678', 'firstName': 'Asha', 'lastName': 'Rao', 'email': 'asha@example.com'});
      case 'PATCH /b2c/profile':
        return (200, c.body);
      case 'GET /b2c/flights/airports':
        return (200, [{'code': 'HYD', 'city': 'Hyderabad'}, {'code': 'DEL', 'city': 'New Delhi'}, {'code': 'BOM', 'city': 'Mumbai'}]);
      case 'GET /b2c/flights/search':
        return (200, [
          _flight('${q['from']}-q1', '6E 2031', '${q['from']}', '${q['to']}', 489900),
          _flight('${q['from']}-q2', 'AI 865', '${q['from']}', '${q['to']}', 562000),
        ]);
      case 'POST /b2c/flights/bookings':
        return (201, {'id': _order('FLIGHT', 1000000, {'from': 'HYD', 'to': 'DEL', 'travellers': c.body['travellers']})['id']});
      case 'GET /b2c/buses/cities':
        return (200, ['Delhi', 'Jaipur']);
      case 'GET /b2c/buses/search':
        return (200, [{
          'quoteId': 'bus1', 'operator': 'Zingbus', 'from': q['from'], 'to': q['to'],
          'departureAt': '2030-01-15T07:00:00+05:30', 'arrivalAt': '2030-01-15T09:00:00+05:30', 'farePaise': 89900,
          'boardingPoints': ['Delhi Central ISBT'], 'droppingPoints': ['Jaipur Circle'],
        }]);
      case 'POST /b2c/buses/bookings':
        return (201, {'id': _order('BUS', 89900, {'operator': 'Zingbus'})['id']});
      case 'GET /b2c/recharge/operators':
        return (200, [{'id': 'airtel', 'name': 'Airtel'}, {'id': 'jio', 'name': 'Jio'}]);
      case 'GET /b2c/recharge/plans':
        return (200, [{'id': 'p299', 'amountPaise': 29900, 'validity': '28 days', 'description': '2 GB/day'}]);
      case 'POST /b2c/recharge/orders':
        return (201, {'id': _order('RECHARGE', 29900, {'mobile': c.body['mobile']})['id']});
      case 'GET /b2c/bills/categories':
        return (200, [
          {'id': 'electricity', 'name': 'Electricity', 'billerCount': 2, 'billers': [
            {'id': 'FETCH1', 'name': 'BSES Rajdhani', 'idLabel': 'CA number'},
            {'id': 'QUICK1', 'name': 'Quick Power', 'idLabel': 'CA number'},
          ]},
          {'id': 'water', 'name': 'Water', 'billerCount': 0, 'billers': []},
        ]);
      case 'GET /b2c/bills/billers/FETCH1' || 'GET /b2c/bills/billers/QUICK1':
        final quick = p.last == 'QUICK1';
        return (200, {
          'id': p.last, 'name': quick ? 'Quick Power' : 'BSES Rajdhani', 'categoryName': 'Electricity',
          'inputs': [{'name': 'CA number', 'type': 'ALPHANUMERIC', 'optional': false, 'minLength': 3, 'maxLength': 30, 'pattern': null, 'options': []}],
          'fetchRequirement': quick ? 'NOT_SUPPORTED' : 'MANDATORY',
          'validationRequirement': quick ? 'MANDATORY' : 'NOT_SUPPORTED',
          'quickPay': quick, 'exactness': 'EXACT', 'hasPlans': false,
          'paymentModes': [{'name': 'UPI', 'minPaise': 0, 'maxPaise': 0}, {'name': 'Wallet', 'minPaise': 0, 'maxPaise': 100}],
        });
      case 'POST /b2c/bills/fetch':
        return (200, {'quoteId': 'bill1', 'amountPaise': 124050, 'convenienceFeePaise': 500, 'customerName': 'Asha Rao', 'consumerNumber': '102345678', 'dueDate': '2030-01-20', 'amountOptions': []});
      case 'POST /b2c/bills/validate':
        return (200, {'validationId': 'val1'});
      case 'POST /b2c/bills/orders':
        return (201, {'id': _order('BILL', 124550, {'biller': 'BSES Rajdhani', 'paymentMode': c.body['paymentMode']})['id']});
      case 'GET /b2c/bills/complaint-dispositions':
        return (200, ['Duplicate Payment']);
      case 'POST /b2c/bills/complaints':
        return (201, {'complaintId': 'CMP1'});
      case 'GET /b2c/bills/complaints':
        return (200, [{'complaintId': 'CMP0', 'status': 'ASSIGNED', 'disposition': 'Duplicate Payment'}]);
      case 'GET /b2c/bills/complaints/CMP0':
        return (200, {'complaintId': 'CMP0', 'status': 'RESOLVED', 'assignedTo': 'BBPOU'});
      case 'POST /b2c/bills/lookup/send-otp':
        return (200, {'requestId': 'look1', 'devOtp': '654321'});
      case 'POST /b2c/bills/lookup/verify-otp':
        return (200, {'lookupToken': 'lt1'});
      case 'GET /b2c/bills/transactions':
        return (200, [{'txnRefId': 'TXN123', 'billerName': 'BSES Rajdhani', 'amountPaise': 124050, 'status': 'SUCCESS'}]);
      case 'GET /b2c/orders':
        final list = orders.values.toList().reversed.where((o) => q['type'] == null || o['type'] == q['type']);
        return (200, list.toList());
      case 'GET /b2c/passengers':
        return (200, passengers);
      case 'POST /b2c/passengers':
        passengers.add({'id': 'p${++_next}', ...c.body});
        return (201, passengers.last);
      case 'GET /b2c/offers':
        return (200, [{'code': 'FLY500', 'title': 'Save ₹500', 'service': 'FLIGHT'}]);
      case 'POST /b2c/offers/preview':
        return c.body['code'] == 'FLY500' ? (200, {'discountPaise': 50000}) : (409, 'OFFER_NOT_APPLICABLE');
      case 'POST /b2c/support/tickets':
        tickets.add({'id': 'TKT1', 'status': 'OPEN', ...c.body});
        return (201, tickets.last);
      case 'GET /b2c/support/tickets':
        return (200, tickets);
      case 'GET /b2c/support/tickets/TKT1':
        return (200, tickets.first);
      case 'POST /b2c/contact':
        return (201, {});
      case 'GET /b2c/content/destinations':
        return (200, ['Goa']);
      case 'GET /b2c/content/faqs':
        return (200, [{'question': 'How do I book a flight?', 'answer': 'Search and pay.'}]);
      case 'GET /health/live' || 'GET /health/ready':
        return (200, {'status': 'ok'});
    }
    if (p[0] == 'flights' && p[1] == 'seats') {
      return (200, [
        for (final row in [1, 2])
          for (final col in ['A', 'B', 'C', 'D', 'E', 'F'])
            {'number': '$row$col', 'farePaise': row == 1 ? 539900 : 489900, 'available': '$row$col' != '2F'},
      ]);
    }
    if (p[0] == 'buses' && p[1] == 'seats') {
      return (200, [for (var i = 1; i <= 8; i++) {'number': 'L$i', 'farePaise': 89900, 'available': i != 2}]);
    }
    if (p[0] == 'passengers' && c.method == 'DELETE') {
      passengers.removeWhere((e) => e['id'] == p[1]);
      return (200, null);
    }
    if (p[0] == 'orders') {
      final order = orders[p[1]];
      if (order == null) return (404, 'NOT_FOUND');
      final action = p.length > 2 ? p[2] : '';
      switch ('${c.method} $action') {
        case 'GET ':
          return (200, order);
        case 'GET offers':
          return (200, [{'code': 'BILL5', 'title': '5% off', 'discountPaise': 100, 'applicable': true}]);
        case 'POST apply-offer':
          order..['offerCode'] = c.body['code']..['discountPaise'] = 100..['payablePaise'] = (order['totalPaise'] as int) - 100;
          return (200, order);
        case 'DELETE offer':
          order..remove('offerCode')..['discountPaise'] = 0..['payablePaise'] = order['totalPaise'];
          return (200, order);
        case 'POST pay':
          return (503, 'SERVICE_UNAVAILABLE');
        case 'POST test-confirm':
          order..['status'] = 'CONFIRMED'..['providerReference'] = 'PNR${p[1]}';
          return (200, order);
        case 'GET cancellation':
          return (200, {'chargePaise': 100000, 'refundPaise': 900000});
        case 'POST cancel':
          order..['status'] = 'CANCELLED'..['refundStatus'] = 'PENDING';
          return (200, order);
      }
    }
    return (404, 'NOT_FOUND');
  }
}

/// Saved preferences of a signed-in customer.
const signedIn = <String, Object>{
  'is_login': true,
  'user': '9812345678',
  'auth_token': 'access-1',
  'refresh_token': 'refresh-1',
};

/// Tests run offline, so the Roboto that ships with the Flutter SDK stands in
/// for Inter under the family names google_fonts asks for.
Future<void> loadFonts() async {
  GoogleFonts.config.allowRuntimeFetching = false;
  final dir = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  const weights = {'regular': 'Regular', '500': 'Medium', '600': 'Medium', '700': 'Bold', '800': 'Black'};
  for (final MapEntry(:key, :value) in weights.entries) {
    final bytes = File('$dir/Roboto-$value.ttf').readAsBytesSync();
    await (FontLoader('Inter_$key')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

Future<FakeServer> startApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  Map<String, Object> prefs = const {},
  FakeServer? server,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final fake = server ?? FakeServer();
  ApiService.dio.httpClientAdapter = fake;
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.padding = const FakeViewPadding(top: 44, bottom: 34);
  tester.view.viewPadding = const FakeViewPadding(top: 44, bottom: 34);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: const ValueKey('shot'),
      child: ProviderScope(retry: (_, _) => null, child: const MyApp()),
    ),
  );
  return fake;
}

/// Lets pending requests finish and the screen settle.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
  }
  await tester.pumpAndSettle();
}

Future<void> shot(WidgetTester tester, String name) async {
  await settle(tester);
  if (shotsDir.isEmpty) return;
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$shotsDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// Scrolls to the widget if needed, taps it and waits.
Future<void> tap(WidgetTester tester, Object target) async {
  await settle(tester);
  var finder = switch (target) {
    String text => find.text(text),
    Finder f => f,
    _ => throw ArgumentError(target),
  };
  // Long pages build their rows lazily.
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).last);
  }
  await tester.ensureVisible(finder.last);
  await tester.pumpAndSettle();
  await tester.tap(finder.last);
  await settle(tester);
}

/// Types into the input card with the given label.
Future<void> type(WidgetTester tester, String label, String text) async {
  await settle(tester);
  final card = find.ancestor(of: find.text(label), matching: find.byType(Column)).first;
  final field = find.descendant(of: card, matching: find.byType(TextField));
  await tester.ensureVisible(field.first);
  await tester.enterText(field.first, text);
  await settle(tester);
}

Finder seat(String id) => find.byKey(ValueKey('seat-$id'));
Finder get back => find.byKey(const ValueKey('back'));
