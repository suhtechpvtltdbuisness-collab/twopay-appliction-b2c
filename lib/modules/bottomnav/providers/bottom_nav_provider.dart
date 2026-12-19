import 'package:flutter_riverpod/flutter_riverpod.dart';

enum HomeTab { home, bookings, wallet, history, profile }

/// Currently selected bottom navigation tab.
class BottomNavNotifier extends Notifier<HomeTab> {
  @override
  HomeTab build() => HomeTab.home;

  void select(HomeTab tab) => state = tab;
}

final bottomNavProvider = NotifierProvider<BottomNavNotifier, HomeTab>(
  BottomNavNotifier.new,
);
