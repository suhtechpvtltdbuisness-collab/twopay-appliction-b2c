import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../widgets/bottom_bar.dart';
import '../../history/screens/history_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../wallet/screens/wallet_screen.dart';
import '../providers/bottom_nav_provider.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  static const _tabs = [HomeTab.home, HomeTab.wallet, HomeTab.history, HomeTab.profile];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(bottomNavProvider);
    return PopScope(
      // The system back button returns to Home before leaving the app.
      canPop: tab == HomeTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(bottomNavProvider.notifier).select(HomeTab.home);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tabs.indexOf(tab),
          children: const [HomeScreen(), WalletScreen(), HistoryScreen(), ProfileScreen()],
        ),
        bottomNavigationBar: const TpBottomBar(),
      ),
    );
  }
}
