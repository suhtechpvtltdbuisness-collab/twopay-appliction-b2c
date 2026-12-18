import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Currently selected bottom navigation tab index.
class BottomNavNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final bottomNavProvider = NotifierProvider.autoDispose<BottomNavNotifier, int>(
  BottomNavNotifier.new,
);
