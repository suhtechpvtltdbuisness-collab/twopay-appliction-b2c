import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modules/bottomnav/providers/bottom_nav_provider.dart';
import '../roots/routes.dart';
import 'ui.dart';

class TpBottomBar extends ConsumerWidget {
  /// Set when the bar sits on a pushed screen rather than the home shell.
  final bool standalone;
  const TpBottomBar({super.key, this.standalone = false});

  static const _items = [
    (HomeTab.home, TpIcons.home, 'Home'),
    (HomeTab.bookings, TpIcons.send, 'Bookings'),
    (HomeTab.wallet, TpIcons.wallet, 'Wallet'),
    (HomeTab.history, TpIcons.clock, 'History'),
    (HomeTab.profile, TpIcons.user, 'Profile'),
  ];

  void _select(BuildContext context, WidgetRef ref, HomeTab tab) {
    // Bookings is a full screen of its own in the design.
    if (tab == HomeTab.bookings) {
      Navigator.pushNamed(context, AppRoutes.bookings);
      return;
    }
    ref.read(bottomNavProvider.notifier).select(tab);
    if (standalone) Navigator.popUntil(context, ModalRoute.withName(AppRoutes.home));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final current = standalone ? HomeTab.home : ref.watch(bottomNavProvider);
    return Container(
      decoration: BoxDecoration(color: c.surface, border: Border(top: BorderSide(color: c.greenLine))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              for (final (tab, icon, label) in _items)
                Expanded(
                  child: Semantics(
                    selected: tab == current,
                    button: true,
                    child: InkWell(
                      onTap: () => _select(context, ref, tab),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 48,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: tab == current ? c.greenSoft : null,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: TpIcon(icon, color: tab == current ? c.inkGreen : c.mutedGreen),
                          ),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(label, style: ts(10, tab == current ? w7 : w5, tab == current ? c.inkGreen : c.mutedGreen)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
