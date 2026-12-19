import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const _loggedIn = <String, Object>{'is_login': true, 'user': '+91 98765 43210'};

Future<void> _home(WidgetTester t, {Size size = const Size(390, 844)}) async {
  await startApp(t, prefs: _loggedIn, size: size);
  await t.pump(const Duration(seconds: 2));
  await t.pumpAndSettle();
  expect(find.text('Quick actions'), findsOneWidget);
}

void main() {
  setUpAll(loadFonts);

  testWidgets('splash, onboarding, welcome, sign up, OTP, home, logout', (t) async {
    await startApp(t);
    await t.pump(const Duration(milliseconds: 100));
    await t.runAsync(() async {});
    await t.pump();
    await t.pump(const Duration(seconds: 2));
    await shot(t, '02_onboarding1');
    await tap(t, 'Book Flights &\nBuses');
    await shot(t, '03_onboarding2');
    await tap(t, 'Recharge & Pay\nBills');
    await shot(t, '04_onboarding3');
    await tap(t, 'Secure & Easy\nPayments');
    await shot(t, '05_welcome');

    await tap(t, 'Already have an account? Log in');
    await shot(t, '06_login');
    await tap(t, 'Sign up');
    await shot(t, '06_signup');
    await tap(t, 'Send demo OTP');
    await shot(t, '07_otp');
    await tap(t, 'Use demo code 482619');
    await shot(t, '07_otp_entered');
    await tap(t, 'Verify and continue');
    await shot(t, '08_home');

    await tap(t, 'Profile');
    await shot(t, '18_profile');
    await tap(t, 'Log out');
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('round trip: search to e-ticket', (t) async {
    await _home(t);
    await tap(t, 'Flights');
    await shot(t, 'f01_search');
    await tap(t, 'Search flights');
    await shot(t, 'f02_results');
    await tap(t, 'Select flight');
    await shot(t, 'f03_seats_empty');
    expect(find.text('Select a seat for each traveller'), findsOneWidget);
    await tap(t, seat('12A'));
    await shot(t, 'f04_seats_one');
    await tap(t, seat('12B'));
    await shot(t, 'f05_seats_two');
    await tap(t, 'Confirm outbound seats');
    await tap(t, 'View saved outbound seats');
    await shot(t, 'f06_saved');
    await tap(t, 'Resume return step');
    await shot(t, 'f07_return_results');
    await tap(t, 'Select flight');
    await tap(t, seat('8D'));
    await tap(t, seat('8E'));
    await shot(t, 'f08_return_seats');
    await tap(t, 'Continue to passenger details');
    await shot(t, 'f09_passengers');
    await tap(t, 'Review fare summary');
    await shot(t, 'f10_fare');
    expect(find.text('₹22,256'), findsOneWidget);
    await tap(t, 'Continue to payment');
    await shot(t, 'f11_payment');
    await tap(t, 'Simulate payment  ·  ₹22,256');
    await shot(t, 'f12_confirmed');
    expect(find.text('TP7K2Q'), findsOneWidget);
    await tap(t, 'View e-ticket');
    await shot(t, 'f13_ticket');
    await tap(t, 'Back to bookings');
    await shot(t, 'f14_bookings');
  });

  testWidgets('one way, pickers, swap and seat rules', (t) async {
    await _home(t);
    await tap(t, 'Flights');
    await tap(t, 'One way');
    await tap(t, 'From city');
    await shot(t, 'f15_airports');
    await tap(t, 'Back to search');
    await tap(t, 'Departure');
    await shot(t, 'f16_dates');
    await tap(t, 'Back to search');
    await tap(t, 'Passengers');
    await shot(t, 'f17_travellers');
    await tap(t, 'Back to search');
    await tap(t, find.text('↑↓'));
    await shot(t, 'f18_swapped');
    await tap(t, 'Restore demo route');
    await tap(t, 'Search flights');
    await tap(t, 'Select flight');
    // Occupied seats and a third seat are ignored; tapping again frees a seat.
    await tap(t, seat('8A'));
    expect(find.text('Not selected'), findsNWidgets(2));
    await tap(t, seat('12A'));
    await tap(t, seat('12B'));
    await tap(t, seat('13A'));
    expect(find.text('Not selected'), findsNothing);
    await tap(t, seat('12B'));
    expect(find.text('Not selected'), findsOneWidget);
    await tap(t, 'Clear');
    expect(find.text('Not selected'), findsNWidgets(2));
    await tap(t, seat('12A'));
    await tap(t, seat('12B'));
    await tap(t, 'Continue to passenger details');
    await tap(t, 'Review fare summary');
    await shot(t, 'f19_fare_oneway');
    await tap(t, 'Continue to payment');
    await tap(t, 'Simulate payment  ·  ₹10,898');
    expect(find.text('TP4M8R'), findsOneWidget);
    await tap(t, 'View bookings');
    await tap(t, back);
    expect(find.text('You’re ready to fly'), findsOneWidget);
  });

  testWidgets('bus booking', (t) async {
    await _home(t);
    await tap(t, 'Buses');
    await shot(t, '11_bus_seats');
    await tap(t, 'Continue');
    expect(find.text('Select a seat'), findsOneWidget);
    await tap(t, 'L1');
    await tap(t, 'Boarding point');
    await shot(t, '11_boarding_sheet');
    await tap(t, 'City centre');
    await t.pump(const Duration(seconds: 5));
    await tap(t, 'Continue');
    await shot(t, 'b01_review');
    await tap(t, 'Simulate payment  ·  ₹650');
    await shot(t, 'b02_done');
    await tap(t, 'View history');
    expect(find.text('Bus booking • ₹650'), findsNWidgets(2));
  });

  testWidgets('recharge: both plans', (t) async {
    await _home(t);
    await tap(t, 'Recharge');
    await shot(t, '12_recharge');
    await tap(t, 'Operator');
    await shot(t, '12_operator_sheet');
    await tap(t, 'Airtel');
    await tap(t, '₹599');
    await tap(t, 'Continue to pay');
    await shot(t, 'r01_review');
    await tap(t, 'Simulate payment  ·  ₹599');
    await shot(t, 'r02_done');
    await tap(t, 'Back to home');

    await tap(t, 'Recharge');
    await tap(t, '₹299');
    await tap(t, 'Continue to pay');
    await shot(t, '14_payment');
    await tap(t, 'Net banking');
    await tap(t, 'Pay ₹299');
    await shot(t, '15_success');
    await tap(t, 'Download receipt');
    await shot(t, 'r03_receipt');
    await tap(t, 'View history');
    await shot(t, '17_history_after');
  });

  testWidgets('all five bills', (t) async {
    await _home(t);
    await tap(t, 'Bills');
    await shot(t, '13_bills');
    await tap(t, back);
    await tap(t, 'Wallet');
    await shot(t, '16_wallet');
    for (final (name, amount) in [('Electricity', '₹1,240'), ('Water', '₹480'), ('Gas', '₹896'), ('Broadband', '₹799'), ('FASTag', '₹500')]) {
      await tap(t, 'Wallet');
      await tap(t, name);
      await shot(t, 'bill_${name}_review');
      await tap(t, 'Simulate payment  ·  $amount');
      await shot(t, 'bill_${name}_done');
      await tap(t, 'Back to home');
    }
  });

  testWidgets('history entries, profile pages and support', (t) async {
    await _home(t);
    await tap(t, 'History');
    await shot(t, '17_history');
    for (final entry in ['Flight HYD → DEL', 'Electricity bill • ₹1,240', 'Bus booking • ₹650', 'Mobile recharge • ₹299']) {
      await tap(t, entry);
      await tap(t, back);
    }
    await tap(t, 'Profile');
    await tap(t, 'Personal details');
    await shot(t, 'p01_details');
    await tap(t, 'Back to profile');
    await tap(t, 'KYC (retailers)');
    await tap(t, 'Back to profile');
    await tap(t, 'Saved billers');
    await shot(t, 'p02_billers');
    await tap(t, back);
    await tap(t, 'Purple');
    await shot(t, 'p03_purple');
    await tap(t, 'Dark');
    await shot(t, 'p04_dark');
    await tap(t, 'Home');
    await shot(t, 'p05_dark_home');
    await tap(t, 'Profile');
    await tap(t, 'Green');
    await tap(t, 'Help & support');
    await shot(t, '19_support');
    await tap(t, 'FAQs');
    await shot(t, 'p06_faqs');
    await tap(t, 'Back to support');
    await tap(t, 'Raise a ticket');
    await shot(t, 'p07_ticket');
    await tap(t, 'Submit demo request');
    await shot(t, 'p08_recorded');
    await tap(t, 'Back to support');
    expect(find.text('Get in touch'), findsOneWidget);
  });

  testWidgets('mobile number is typed in place', (t) async {
    await startApp(t, prefs: {'onboarding_seen': true});
    await t.pump(const Duration(seconds: 2));
    await tap(t, 'Already have an account? Log in');
    await t.enterText(find.byType(TextField), '98111');
    await tap(t, 'Send demo OTP');
    expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.enterText(find.byType(TextField), '+91 9812345678');
    expect(find.text('98123 45678'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await tap(t, 'Send demo OTP');
    expect(find.text('Use demo code 482619'), findsOneWidget);
  });

  for (final size in const [Size(320, 568), Size(360, 640), Size(430, 932)]) {
    testWidgets('no layout overflow at ${size.width}x${size.height}', (t) async {
      await _home(t, size: size);
      await tap(t, 'Flights');
      await tap(t, 'Search flights');
      await tap(t, 'Select flight');
      await tap(t, seat('12A'));
      await tap(t, seat('12B'));
      await tap(t, 'Confirm outbound seats');
      await tap(t, 'Select flight');
      await tap(t, seat('8D'));
      await tap(t, seat('8E'));
      await tap(t, 'Continue to passenger details');
      await tap(t, 'Review fare summary');
      await tap(t, 'Continue to payment');
      await tap(t, 'Simulate payment  ·  ₹22,256');
      await tap(t, 'View e-ticket');
      await tap(t, back);
      await tap(t, 'View bookings');
      await tap(t, 'Bus demo');
      await tap(t, back);
      await tap(t, back);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('start screens fit ${size.width}x${size.height}', (t) async {
      await startApp(t, size: size);
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
    });
  }
}
