import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/sharedpreferences_service.dart';
import '../utils/theme/palette.dart';
import 'demo_data.dart';
import 'models.dart';
import 'repository.dart';

final repositoryProvider = Provider<TwoPayRepository>(
  (ref) => const MockRepository(),
);

class BookingsNotifier extends Notifier<List<Booking>> {
  @override
  List<Booking> build() => [
    Booking('TP7K2Q', [
      Leg(outboundFlights.first, hyderabad, delhi, departureDate, const ['12A', '12B']),
      Leg(returnFlights.first, delhi, hyderabad, returnDate, const ['8D', '8E']),
    ], passengers),
    Booking('TP4M8R', [
      Leg(outboundFlights.first, hyderabad, delhi, departureDate, const ['12A', '12B']),
    ], passengers),
  ];

  void save(Booking booking) => state = [
    for (final b in state)
      if (b.reference == booking.reference) booking else b,
  ];
}

final bookingsProvider = NotifierProvider<BookingsNotifier, List<Booking>>(
  BookingsNotifier.new,
);

class HistoryNotifier extends Notifier<List<Activity>> {
  @override
  List<Activity> build() {
    final bus = busOrder(boardingPoints.first, 'L1');
    return [
      const Activity(ActivityType.flight, 'Flight HYD → DEL', 'Sample • Confirmed', bookingReference: 'TP7K2Q'),
      Activity(ActivityType.bill, 'Electricity bill • ₹1,240', 'Sample • Successful', order: billOrder(billCategories.first)),
      Activity(ActivityType.bus, 'Bus booking • ₹650', 'Sample • Refund in progress', pending: true, order: bus),
      Activity(ActivityType.recharge, 'Mobile recharge • ₹299', 'Sample • Successful', order: rechargeOrder(rechargePlans.first, demoMobile, 'Airtel')),
    ];
  }

  void add(Activity activity) => state = [activity, ...state];
}

final historyProvider = NotifierProvider<HistoryNotifier, List<Activity>>(
  HistoryNotifier.new,
);

class ThemeNotifier extends Notifier<AppThemeChoice> {
  static const _key = 'app_theme';

  @override
  AppThemeChoice build() => AppThemeChoice.green;

  Future<void> restore() async {
    final prefs = await SharedPreferencesService.getInstance();
    final saved = prefs.getString(_key);
    state = AppThemeChoice.values.asNameMap()[saved] ?? AppThemeChoice.green;
  }

  Future<void> select(AppThemeChoice choice) async {
    state = choice;
    final prefs = await SharedPreferencesService.getInstance();
    await prefs.setString(_key, choice.name);
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, AppThemeChoice>(
  ThemeNotifier.new,
);
