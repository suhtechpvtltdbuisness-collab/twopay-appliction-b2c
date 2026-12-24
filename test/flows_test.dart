import 'package:applications/modules/payments/screens/payment_screens.dart';
import 'package:applications/services/api_service.dart';
import 'package:applications/services/network_exceptions.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'package:applications/modules/auth/repository/auth_repository.dart';
import 'package:applications/modules/flights/repository/flights_repository.dart';
import 'package:applications/modules/home/repository/home_repository.dart';
import 'package:applications/modules/orders/repository/orders_repository.dart';
import 'package:applications/modules/recharge/repository/recharge_repository.dart';
import 'package:applications/modules/support/repository/support_repository.dart';
import 'package:applications/modules/flights/models/requests/offer_preview_request.dart';
import 'package:applications/modules/orders/models/order.dart';
import 'package:applications/modules/recharge/models/requests/create_recharge_request.dart';

Future<FakeServer> _home(WidgetTester t, {Size size = const Size(390, 844), FakeServer? server}) async {
  final fake = await startApp(t, prefs: signedIn, size: size, server: server);
  await t.pump(const Duration(seconds: 2));
  await settle(t);
  expect(find.text('Quick actions'), findsOneWidget);
  return fake;
}

/// Pays the order on screen through the test gateway.
Future<void> _payTest(WidgetTester t, String amount) async {
  await tap(t, 'Pay $amount');
  await tap(t, 'Complete as test payment');
}

/// Fills one passenger and picks today's month for the date of birth.
Future<void> _passenger(WidgetTester t, String name) async {
  await type(t, 'FULL NAME', name);
  await tap(t, 'Select date of birth');
  await tap(t, 'OK');
  await tap(t, 'Select gender');
  await tap(t, 'Female');
}

void main() {
  setUpAll(loadFonts);

  testWidgets('onboarding, sign up, OTP, home, logout', (t) async {
    final server = await startApp(t);
    await t.pump(const Duration(milliseconds: 100));
    await t.runAsync(() async {});
    await t.pump();
    await t.pump(const Duration(seconds: 2));
    await tap(t, 'Book Flights &\nBuses');
    await tap(t, 'Recharge & Pay\nBills');
    await tap(t, 'Secure & Easy\nPayments');
    await tap(t, 'Get Started');
    await type(t, 'FULL NAME', 'Asha Rao');
    await type(t, 'MOBILE NUMBER', '9812345678');
    await tap(t, 'Send OTP');
    expect(server.last('POST', '/b2c/auth/send-otp').body, {'countryCode': '+91', 'mobile': '9812345678', 'acceptedTerms': true});

    // A wrong code shows the server's message and stays.
    await t.enterText(find.byType(TextField), '000000');
    await tap(t, 'Verify and continue');
    expect(find.text('INVALID_OTP'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.enterText(find.byType(TextField), '123456');
    await tap(t, 'Verify and continue');
    expect(find.text('Quick actions'), findsOneWidget);
    expect(server.last('PATCH', '/b2c/profile').body, {'firstName': 'Asha', 'lastName': 'Rao'});
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('refresh_token'), 'refresh-1');

    await tap(t, 'Profile');
    await tap(t, 'Log out');
    await shot(t, 'logout_dialog');
    // Cancelling keeps the session.
    await tap(t, 'Cancel');
    expect(find.text('Yes, log out'), findsNothing);
    expect(server.count('POST', '/b2c/auth/logout'), 0);
    expect(prefs.getString('refresh_token'), 'refresh-1');
    await tap(t, 'Log out');
    await tap(t, 'Yes, log out');
    expect(find.text('Yes, log out'), findsNothing);
    expect(find.text('Get Started'), findsOneWidget);
    expect(server.last('POST', '/b2c/auth/logout').body, {'refreshToken': 'refresh-1'});
    expect(prefs.getString('refresh_token'), isNull);
  });

  testWidgets('a test OTP in the response is filled in, also after resend', (t) async {
    final server = FakeServer();
    server.overrides['POST /b2c/auth/send-otp'] =
        (_) => (200, {'requestId': 'req1', 'resendAfterSeconds': 1, 'devOtp': '111111'});
    server.overrides['POST /b2c/auth/resend-otp'] = (_) => (200, {'resendAfterSeconds': 30, 'devOtp': '123456'});
    await startApp(t, prefs: {'onboarding_seen': true}, server: server);
    await t.pump(const Duration(seconds: 2));
    await settle(t);
    if (find.text('Get Started').evaluate().isNotEmpty) {
      await tap(t, 'Get Started');
    }
    await type(t, 'FULL NAME', 'Asha Rao');
    await type(t, 'MOBILE NUMBER', '9812345678');
    await tap(t, 'Send OTP');
    String code() => t.widget<TextField>(find.byType(TextField)).controller!.text;
    expect(code(), '111111');
    await t.pump(const Duration(seconds: 2));
    await tap(t, find.textContaining('Resend'));
    expect(server.last('POST', '/b2c/auth/resend-otp').body, {'requestId': 'req1'});
    expect(code(), '123456');
    await tap(t, 'Verify and continue');
    expect(find.text('Quick actions'), findsOneWidget);
  });

  testWidgets('OTP: half-typed codes stay editable, resend shows progress', (t) async {
    final server = FakeServer();
    server.overrides['POST /b2c/auth/send-otp'] = (_) => (200, {'requestId': 'req1', 'resendAfterSeconds': 1});
    await startApp(t, prefs: {'onboarding_seen': true}, server: server);
    await t.pump(const Duration(seconds: 2));
    await settle(t);
    if (find.text('Get Started').evaluate().isNotEmpty) {
      await tap(t, 'Get Started');
    }
    await type(t, 'FULL NAME', 'Asha Rao');
    await type(t, 'MOBILE NUMBER', '9812345678');
    await tap(t, 'Send OTP');

    String code() => t.widget<TextField>(find.byType(TextField)).controller!.text;
    // Types like a keyboard: only works while the field is really connected.
    Future<void> key(String text) async {
      expect(t.testTextInput.isVisible, isTrue);
      t.testTextInput.updateEditingValue(
        TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length)),
      );
      await t.pumpAndSettle();
      expect(code(), text);
    }

    await key('123');
    // The keyboard is closed half way, then a tap on the boxes reopens it.
    t.testTextInput.hide();
    await t.tap(find.byType(TextField));
    await t.pumpAndSettle();
    await key('1234');
    // Completing the code and deleting a digit switches the page both ways.
    await key('123456');
    expect(find.text('Verify and continue'), findsOneWidget);
    await key('12345');
    expect(find.text('Verify and continue'), findsNothing);
    await key('000000');
    await shot(t, 'otp_full');

    // A refused code is cleared and can be retyped at once.
    await tap(t, 'Verify and continue');
    expect(code(), '');
    await key('12');
    await shot(t, 'otp_half');

    await t.pump(const Duration(seconds: 2));
    await t.tap(find.text('Resend OTP'));
    await t.pump();
    expect(find.text('Sending OTP…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await settle(t);
    expect(find.text('New OTP sent to +91 9812345678'), findsOneWidget);
    expect(find.textContaining('Resend OTP in'), findsOneWidget);
    expect(server.count('POST', '/b2c/auth/resend-otp'), 1);
    expect(code(), '');
    await shot(t, 'otp_resent');
    await key('123456');
    await tap(t, 'Verify and continue');
    expect(find.text('Quick actions'), findsOneWidget);
  });

  testWidgets('flight: search, seat, book, pay, cancel', (t) async {
    final server = await _home(t);
    await tap(t, 'Flights');
    await tap(t, 'Search flights');
    final q = server.last('GET', '/b2c/flights/search').query;
    expect([q['from'], q['to'], q['adults']], ['HYD', 'DEL', 1]);
    await shot(t, 'f02_results');
    await tap(t, find.text('Select flight').first);
    await tap(t, seat('2F')); // occupied
    expect(find.text('Not selected'), findsOneWidget);
    await tap(t, seat('1A'));
    await shot(t, 'f03_seats');
    await tap(t, 'Continue to passenger details');
    await tap(t, 'Review fare summary');
    expect(find.text('Enter the name of passenger 1'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await type(t, 'FULL NAME', 'Asha Rao');
    // Adult date of birth: the picker opens on 1995.
    await tap(t, 'Select date of birth');
    await tap(t, 'OK');
    await tap(t, 'Select gender');
    await tap(t, 'Female');
    await type(t, 'CONTACT EMAIL', 'asha@example.com');
    await tap(t, 'Review fare summary');
    expect(find.text('₹5,399'), findsNWidgets(2));
    await type(t, 'COUPON CODE (OPTIONAL)', 'fly500');
    await tap(t, 'Apply coupon');
    expect(find.text('₹4,899'), findsOneWidget);
    await shot(t, 'f10_fare');
    await tap(t, 'Continue to payment');
    await tap(t, 'Create booking');

    final body = server.last('POST', '/b2c/flights/bookings').body;
    expect(body['quoteId'], 'HYD-q1');
    expect(body['offerCode'], 'FLY500');
    expect(body['contact'], {'mobile': '9812345678', 'email': 'asha@example.com'});
    expect((body['travellers'] as List).single, {'name': 'Asha Rao', 'age': isA<int>(), 'gender': 'FEMALE', 'dob': '1995-01-01', 'seat': '1A'});

    await shot(t, 'f11_review');
    await _payTest(t, '₹10,000');
    expect(find.text('You’re ready to fly'), findsOneWidget);
    expect(find.text('PNRorder1'), findsOneWidget);
    await shot(t, 'f12_confirmed');
    await tap(t, 'View e-ticket');
    await shot(t, 'f13_ticket');
    await tap(t, 'Cancel booking');
    expect(find.text('Refund ₹9,000'), findsOneWidget);
    await tap(t, 'Confirm cancellation');
    expect(server.count('POST', '/b2c/orders/order1/cancel'), 1);
    expect(find.text('Refund: Pending'), findsOneWidget);
  });

  testWidgets('round trip books each direction once, even after a failure', (t) async {
    final server = FakeServer();
    var fail = true;
    server.overrides['POST /b2c/flights/bookings'] = (c) {
      if (c.body['quoteId'] == 'DEL-q1' && fail) {
        fail = false;
        return (500, 'INTERNAL_ERROR');
      }
      final id = 'o-${c.body['quoteId']}';
      server.orders[id] = {'id': id, 'type': 'FLIGHT', 'status': 'PENDING_PAYMENT', 'totalPaise': 489900};
      return (201, {'id': id});
    };
    await _home(t, server: server);
    await tap(t, 'Flights');
    await tap(t, 'Round trip');
    await tap(t, 'Search flights');
    await tap(t, find.text('Select flight').first);
    await tap(t, 'Continue without seats');
    await tap(t, find.text('Select flight').first);
    await tap(t, 'Continue without seats');
    await _passenger(t, 'Asha Rao');
    await type(t, 'CONTACT EMAIL', 'asha@example.com');
    await tap(t, 'Review fare summary');
    await tap(t, 'Continue to payment');
    await tap(t, 'Create booking');
    expect(find.text('INTERNAL_ERROR'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await tap(t, 'Create booking');
    final booked = [
      for (final c in server.calls.where((c) => c.path == '/b2c/flights/bookings')) c.body['quoteId'],
    ];
    expect(booked, ['HYD-q1', 'DEL-q1', 'DEL-q1']);
    expect(find.textContaining('PENDING PAYMENT'), findsNWidgets(2));
  });

  testWidgets('bus booking', (t) async {
    final server = await _home(t);
    await tap(t, 'Buses');
    await tap(t, 'Search buses');
    expect(find.text('Choose both cities'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await tap(t, 'From');
    await tap(t, 'Delhi');
    await tap(t, 'To');
    await tap(t, 'Jaipur');
    await tap(t, 'Search buses');
    await shot(t, 'b00_results');
    await tap(t, 'Zingbus · ₹899');
    await tap(t, 'L2'); // booked
    await tap(t, 'Continue');
    expect(find.text('Select a seat'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await tap(t, 'L1');
    await tap(t, 'Boarding point');
    await tap(t, 'Delhi Central ISBT');
    await tap(t, 'Dropping point');
    await tap(t, 'Jaipur Circle');
    await type(t, 'FULL NAME', 'Asha Rao');
    await type(t, 'AGE', '30');
    await tap(t, 'Gender');
    await tap(t, 'Female');
    await type(t, 'CONTACT EMAIL', 'asha@example.com');
    await shot(t, 'b01_seats');
    await tap(t, 'Continue');
    expect(server.last('POST', '/b2c/buses/bookings').body, {
      'quoteId': 'bus1',
      'boardingPoint': 'Delhi Central ISBT',
      'droppingPoint': 'Jaipur Circle',
      'passengers': [{'name': 'Asha Rao', 'age': 30, 'gender': 'FEMALE', 'seat': 'L1'}],
      'contact': {'mobile': '9812345678', 'email': 'asha@example.com'},
    });
    await _payTest(t, '₹899');
    expect(find.text('Bus booking confirmed'), findsOneWidget);
    await tap(t, 'View history');
    expect(find.text('Bus booking • ₹899'), findsWidgets);
  });

  testWidgets('recharge with coupon', (t) async {
    final server = await _home(t);
    await tap(t, 'Recharge');
    await tap(t, 'Continue to pay');
    expect(find.text('Select an operator'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await tap(t, 'Operator');
    await tap(t, 'Airtel');
    await tap(t, '₹299');
    await shot(t, 'r00_plans');
    await tap(t, 'Continue to pay');
    expect(server.last('POST', '/b2c/recharge/orders').body, {'mobile': '9812345678', 'operatorId': 'airtel', 'planId': 'p299'});
    await tap(t, 'TAP TO APPLY BILL5');
    expect(find.text('₹298'), findsOneWidget);
    await tap(t, 'Remove coupon BILL5');
    await _payTest(t, '₹299');
    expect(find.text('Payment successful'), findsOneWidget);
    await shot(t, 'r02_success');
    await tap(t, 'View receipt');
    await shot(t, 'r03_receipt');
  });

  testWidgets('bill: fetch, pay and complain', (t) async {
    final server = await _home(t);
    await tap(t, 'Bills');
    expect(find.text('Water'), findsNothing); // no billers yet
    await tap(t, 'Electricity');
    await tap(t, 'BSES Rajdhani');
    await tap(t, 'Fetch bill');
    expect(find.text('Enter CA number'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await type(t, 'CA number', '102345678');
    await tap(t, 'Fetch bill');
    expect(server.last('POST', '/b2c/bills/fetch').body, {
      'billerId': 'FETCH1',
      'params': [{'name': 'CA number', 'value': '102345678'}],
    });
    await shot(t, 'bill_fetched');
    await tap(t, 'Continue to pay');
    expect(find.text('Wallet'), findsNothing); // above that mode's limit
    await shot(t, 'bill_modes');
    await tap(t, 'Continue · ₹1,245.50');
    expect(server.last('POST', '/b2c/bills/orders').body, {'quoteId': 'bill1', 'paymentMode': 'UPI'});
    await _payTest(t, '₹1,245.50');
    await tap(t, 'View receipt');
    await tap(t, 'Raise a complaint');
    await tap(t, 'Select a reason');
    await tap(t, 'Duplicate Payment');
    await type(t, 'DESCRIPTION', 'Paid twice');
    await tap(t, 'Register complaint');
    expect(server.last('POST', '/b2c/bills/complaints').body, {
      'txnRefId': 'PNRorder1',
      'disposition': 'Duplicate Payment',
      'description': 'Paid twice',
    });
    await t.pump(const Duration(seconds: 5));
    await type(t, 'FIND TRANSACTION BY MOBILE', '9812345678');
    await tap(t, 'Send OTP');
    await tap(t, 'Verify and search');
    expect(server.last('GET', '/b2c/bills/transactions').query['lookupToken'], 'lt1');
    await tap(t, 'TXN123');
    await type(t, 'TRACK BY COMPLAINT ID', 'CMP0');
    await tap(t, 'Track');
    expect(find.text('RESOLVED'), findsOneWidget);
  });

  testWidgets('bill: quick pay validates first', (t) async {
    final server = await _home(t);
    await tap(t, 'Bills');
    await tap(t, 'Electricity');
    await tap(t, 'Quick Power');
    await type(t, 'CA number', '555');
    await type(t, 'Amount in ₹', '250.50');
    await tap(t, 'Continue to pay');
    await tap(t, 'Continue · ₹250.50');
    expect(server.count('POST', '/b2c/bills/validate'), 1);
    expect(server.last('POST', '/b2c/bills/orders').body, {'validationId': 'val1', 'paymentMode': 'UPI', 'amountPaise': 25050});
  });

  testWidgets('profile, saved passengers and support', (t) async {
    final server = await _home(t);
    await tap(t, 'Profile');
    await tap(t, 'Personal details');
    await type(t, 'LAST NAME', 'Iyer');
    await tap(t, 'Save');
    expect(server.last('PATCH', '/b2c/profile').body, {'firstName': 'Asha', 'lastName': 'Iyer', 'email': 'asha@example.com'});
    await tap(t, 'Back to profile');

    await tap(t, 'Saved passengers');
    await type(t, 'FULL NAME', 'Ravi Kumar');
    await type(t, 'AGE', '30');
    await tap(t, 'Select gender');
    await tap(t, 'Male');
    await tap(t, 'Save passenger');
    expect(find.text('Ravi Kumar'), findsOneWidget);
    await tap(t, 'Ravi Kumar');
    await tap(t, 'Delete');
    expect(server.passengers, isEmpty);
    await tap(t, back);

    await tap(t, 'My bill payments');
    await tap(t, back);
    await tap(t, 'Help & support');
    await tap(t, 'FAQs');
    expect(find.text('How do I book a flight?'), findsOneWidget);
    await tap(t, 'Back to support');
    await tap(t, 'Raise a ticket');
    await type(t, 'MESSAGE', 'Refund please');
    await tap(t, 'Submit request');
    await tap(t, 'View ticket');
    expect(find.text('Refund please'), findsOneWidget);
    await tap(t, back);
    await tap(t, 'Back to support');
    await tap(t, 'My tickets');
    await tap(t, back);
    await tap(t, 'Send us a message');
    await type(t, 'NAME', 'Asha');
    await type(t, 'EMAIL', 'asha@example.com');
    await type(t, 'SUBJECT', 'Hello');
    await type(t, 'MESSAGE', 'A question');
    await tap(t, 'Send message');
    expect(server.count('POST', '/b2c/contact'), 1);
  });

  testWidgets('an expired token refreshes once and the screen loads', (t) async {
    final server = FakeServer()..accessToken = 'expired-on-server';
    await _home(t, server: server);
    expect(server.count('POST', '/b2c/auth/refresh-token'), 1);
    expect(find.text('No transactions yet.'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('refresh_token'), 'refresh-2');
  });

  testWidgets('a revoked session returns to the welcome screen', (t) async {
    final server = FakeServer()
      ..accessToken = 'x'
      ..refreshToken = 'y';
    await startApp(t, prefs: signedIn, server: server);
    await t.pump(const Duration(seconds: 2));
    await settle(t);
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('a failed load shows the error and can be retried', (t) async {
    final server = FakeServer();
    var down = true;
    server.overrides['GET /b2c/bills/categories'] = (_) => down ? (503, 'SERVICE_UNAVAILABLE') : (200, []);
    await _home(t, server: server);
    await tap(t, 'Bills');
    expect(find.text('SERVICE_UNAVAILABLE'), findsOneWidget);
    down = false;
    await tap(t, 'Retry');
    expect(find.text('SERVICE_UNAVAILABLE'), findsNothing);
  });

  group('API layer', () {
    late FakeServer server;
    late AuthRepository auth;
    late OrdersRepository orders;
    late SupportRepository support;
    late RechargeRepository recharge;
    late FlightsRepository flights;

    setUp(() {
      SharedPreferences.setMockInitialValues(Map.of(signedIn));
      server = FakeServer();
      ApiService.dio.httpClientAdapter = server;
      auth = AuthRepository();
      orders = OrdersRepository();
      support = SupportRepository();
      recharge = RechargeRepository();
      flights = FlightsRepository();
    });

    test('calls that expire together share one refresh', () async {
      server.accessToken = 'expired';
      await Future.wait([auth.me(), orders.orders(), support.tickets()]);
      expect(server.count('POST', '/b2c/auth/refresh-token'), 1);
    });

    test('a booking is never repeated after a timeout', () async {
      server.overrides['POST /b2c/recharge/orders'] = (c) => throw DioException(
        requestOptions: RequestOptions(path: c.path, method: c.method),
        type: DioExceptionType.receiveTimeout,
      );
      await expectLater(
        recharge.createRecharge(const CreateRechargeRequest(mobile: '9812345678', operatorId: 'airtel', planId: 'p299')),
        throwsA(isA<NetworkException>()),
      );
      expect(server.count('POST', '/b2c/recharge/orders'), 1);
    });

    test('server errors carry their code', () async {
      await expectLater(
        flights.previewOffer(const OfferPreviewRequest(code: 'NO', quoteId: 'q', travellers: 1)),
        throwsA(isA<NetworkException>().having((e) => e.code, 'code', 'OFFER_NOT_APPLICABLE')),
      );
    });

    test('health', () async => expect(await HomeRepository().isReady(), isTrue));

    test('gateway form escapes its values', () {
      final html = gatewayFormHtml('https://pay.example/x?a=1&b=2', {'enc': '"><script>'});
      expect(html, contains('value="&quot;&gt;&lt;script&gt;"'));
      expect(html, contains('action="https://pay.example/x?a=1&amp;b=2"'));
    });

    test('order amounts and expiry', () {
      final order = Order.fromJson({'id': 'o', 'type': 'BUS', 'status': 'PENDING_PAYMENT', 'totalPaise': 100, 'expiresAt': '2020-01-01T00:00:00Z'});
      expect(order.payablePaise, 100);
      expect(order.canPay, isFalse);
      expect(order.statusLabel, 'Expired');
    });
  });

  for (final size in const [Size(320, 568), Size(360, 640), Size(430, 932)]) {
    testWidgets('no layout overflow at ${size.width}x${size.height}', (t) async {
      await _home(t, size: size);
      await tap(t, 'Flights');
      await tap(t, 'Search flights');
      await tap(t, find.text('Select flight').first);
      await tap(t, seat('1A'));
      await tap(t, 'Continue to passenger details');
      await _passenger(t, 'Asha Rao');
      await type(t, 'CONTACT EMAIL', 'asha@example.com');
      await tap(t, 'Review fare summary');
      await tap(t, 'Continue to payment');
      await tap(t, 'Create booking');
      await _payTest(t, '₹10,000');
      await tap(t, 'View e-ticket');
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('start screens fit ${size.width}x${size.height}', (t) async {
      await startApp(t, size: size);
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
    });
  }
}
