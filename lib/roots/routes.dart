import 'package:flutter/material.dart';
import '../modules/auth/screens/login_screen.dart';
import '../modules/auth/screens/otp_screen.dart';
import '../modules/bills/screens/bill_pay_screen.dart';
import '../modules/buses/screens/buses_screen.dart';
import '../modules/flights/screens/flights_screen.dart';
import '../modules/bottomnav/screens/main_shell.dart';
import '../modules/recharge/screens/recharge_screen.dart';
import '../modules/splashandonboarding/splash_screen.dart';

class AppRoutes {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static const String splash = '/';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String home = '/home';
  static const String recharge = '/recharge';
  static const String billPay = '/bill-pay';
  static const String flights = '/flights';
  static const String buses = '/buses';

  static Route<dynamic> generate(RouteSettings s) {
    final Widget page = switch (s.name) {
      splash => const SplashScreen(),
      login => const LoginScreen(),
      otp => OtpScreen(mobile: s.arguments as String? ?? ''),
      home => const MainShell(),
      recharge => const RechargeScreen(),
      billPay => const BillPayScreen(),
      flights => const FlightsScreen(),
      buses => const BusesScreen(),
      _ => const LoginScreen(),
    };
    return MaterialPageRoute(builder: (_) => page, settings: s);
  }
}
