import 'package:flutter/material.dart';
import '../data/models.dart';
import '../modules/auth/screens/login_screen.dart';
import '../modules/auth/screens/otp_screen.dart';
import '../modules/bills/screens/bills_screen.dart';
import '../modules/bottomnav/screens/main_shell.dart';
import '../modules/buses/screens/buses_screen.dart';
import '../modules/flights/screens/checkout_screens.dart';
import '../modules/flights/screens/results_screen.dart';
import '../modules/flights/screens/search_screens.dart';
import '../modules/flights/screens/seats_screen.dart';
import '../modules/flights/screens/ticket_screens.dart';
import '../modules/payments/screens/payment_screens.dart';
import '../modules/profile/screens/account_screens.dart';
import '../modules/recharge/screens/recharge_screen.dart';
import '../modules/splashandonboarding/onboarding_screen.dart';
import '../modules/splashandonboarding/splash_screen.dart';
import '../modules/splashandonboarding/welcome_screen.dart';
import '../modules/support/screens/support_screens.dart';

class AppRoutes {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static const splash = '/';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const login = '/login';
  static const signup = '/signup';
  static const otp = '/otp';
  static const home = '/home';

  static const flights = '/flights';
  static const airports = '/flights/airports';
  static const dates = '/flights/dates';
  static const travellers = '/flights/travellers';
  static const results = '/flights/results';
  static const seats = '/flights/seats';
  static const savedSeats = '/flights/seats/saved';
  static const passengers = '/flights/passengers';
  static const fare = '/flights/fare';
  static const flightPayment = '/flights/payment';
  static const confirmed = '/flights/confirmed';
  static const ticket = '/flights/ticket';
  static const bookings = '/bookings';

  static const buses = '/buses';
  static const recharge = '/recharge';
  static const bills = '/bills';
  static const review = '/pay/review';
  static const paid = '/pay/done';
  static const paymentMethods = '/pay/methods';
  static const success = '/pay/success';
  static const receipt = '/pay/receipt';

  static const personalDetails = '/profile/details';
  static const kyc = '/profile/kyc';
  static const savedBillers = '/profile/billers';
  static const support = '/support';
  static const faqs = '/support/faqs';
  static const raiseTicket = '/support/ticket';
  static const requestRecorded = '/support/recorded';

  static Route<dynamic> generate(RouteSettings s) {
    final args = s.arguments;
    final Widget page = switch (s.name) {
      splash => const SplashScreen(),
      onboarding => const OnboardingScreen(),
      welcome => const WelcomeScreen(),
      login => const LoginScreen(),
      signup => const LoginScreen(signUp: true),
      otp => OtpScreen(mobile: args as String? ?? ''),
      home => const MainShell(),
      flights => const FlightSearchScreen(),
      airports => AirportsScreen(isFrom: args as bool),
      dates => const DatesScreen(),
      travellers => const TravellersScreen(),
      results => ResultsScreen(leg: args as int),
      seats => SeatsScreen(leg: args as int),
      savedSeats => const SavedSeatsScreen(),
      passengers => const PassengersScreen(),
      fare => const FareScreen(),
      flightPayment => const FlightPaymentScreen(),
      confirmed => ConfirmedScreen(booking: args as Booking),
      ticket => TicketScreen(booking: args as Booking),
      bookings => const BookingsScreen(),
      buses => const BusesScreen(),
      recharge => const RechargeScreen(),
      bills => const BillsScreen(),
      review => ReviewScreen(order: args as PaymentOrder),
      paid => PaidScreen(order: args as PaymentOrder),
      paymentMethods => PaymentMethodsScreen(order: args as PaymentOrder),
      success => SuccessScreen(order: args as PaymentOrder),
      receipt => ReceiptScreen(order: args as PaymentOrder),
      personalDetails => const PersonalDetailsScreen(),
      kyc => const KycScreen(),
      savedBillers => const SavedBillersScreen(),
      support => const SupportScreen(),
      faqs => const HelpCentreScreen(),
      raiseTicket => const RaiseTicketScreen(),
      requestRecorded => switch (args as (String, String)) {
        (final reference, final category) => RequestRecordedScreen(reference: reference, category: category),
      },
      _ => const WelcomeScreen(),
    };
    return MaterialPageRoute(builder: (_) => page, settings: s);
  }
}
