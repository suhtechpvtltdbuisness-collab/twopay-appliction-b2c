import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../services/sharedpreferences_service.dart';
import '../utils/theme/palette.dart';
import 'models.dart';
import 'repository.dart';

final repositoryProvider = Provider<TwoPayRepository>(
  (ref) => TwoPayRepository(ApiService.dio),
);

TwoPayRepository _repo(Ref ref) => ref.watch(repositoryProvider);

// Account data is auto-disposed, so it reloads on the next visit and never
// outlives the screens of the user who loaded it.
final profileProvider = FutureProvider.autoDispose<User>((ref) => _repo(ref).me());

/// All orders, or one `FLIGHT`/`BUS`/`RECHARGE`/`BILL` type and journey view.
final ordersProvider = FutureProvider.autoDispose.family<List<Order>, ({String type, String view})>(
  (ref, f) => _repo(ref).orders(type: f.type, view: f.view),
);
const allOrders = (type: '', view: '');

final orderProvider = FutureProvider.autoDispose.family<Order, String>((ref, id) => _repo(ref).order(id));

final orderOffersProvider = FutureProvider.autoDispose.family<List<Offer>, String>(
  (ref, id) => _repo(ref).orderOffers(id),
);

final savedPassengersProvider = FutureProvider.autoDispose<List<SavedPassenger>>(
  (ref) => _repo(ref).passengers(),
);

final ticketsProvider = FutureProvider.autoDispose<List<Ticket>>((ref) => _repo(ref).tickets());
final ticketProvider = FutureProvider.autoDispose.family<Ticket, String>((ref, id) => _repo(ref).ticket(id));
final complaintsProvider = FutureProvider.autoDispose<List<Complaint>>((ref) => _repo(ref).complaints());

// Public content.
final airportsProvider = FutureProvider.autoDispose<List<Airport>>((ref) => _repo(ref).airports());
final busCitiesProvider = FutureProvider.autoDispose<List<String>>((ref) => _repo(ref).busCities());
final operatorsProvider = FutureProvider.autoDispose<List<Operator>>((ref) => _repo(ref).operators());
final plansProvider = FutureProvider.autoDispose.family<List<Plan>, String>((ref, id) => _repo(ref).plans(id));
final billCategoriesProvider = FutureProvider.autoDispose<List<BillCategory>>(
  (ref) => _repo(ref).billCategories(),
);
final billerProvider = FutureProvider.autoDispose.family<Biller, String>((ref, id) => _repo(ref).biller(id));
final billerPlansProvider = FutureProvider.autoDispose.family<List<BillerPlan>, String>(
  (ref, id) => _repo(ref).billerPlans(id),
);
final offersProvider = FutureProvider.autoDispose<List<Offer>>((ref) => _repo(ref).offers());
final destinationsProvider = FutureProvider.autoDispose<List<String>>((ref) => _repo(ref).destinations());
final faqsProvider = FutureProvider.autoDispose<List<Faq>>((ref) => _repo(ref).faqs());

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
