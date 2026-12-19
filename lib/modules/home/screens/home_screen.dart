import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_images.dart';
import '../../../data/demo_data.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/brand.dart';
import '../../../widgets/ui.dart';
import '../../bottomnav/providers/bottom_nav_provider.dart';
import '../../history/screens/history_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final history = ref.watch(historyProvider);
    final recharge = history.firstWhere((a) => a.type == ActivityType.recharge);
    void tab(HomeTab t) => ref.read(bottomNavProvider.notifier).select(t);
    void open(String route) => Navigator.pushNamed(context, route);

    Widget quick(TpIcons icon, String label, String route, {bool peach = false}) => Expanded(
      child: Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => open(route),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: peach ? const Color(0xFFF6D6A8) : c.greenLine),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: peach ? (c.surface == Colors.white ? Palette.peach : const Color(0xFF33260F)) : c.greenSoft,
                  ),
                  child: Center(child: TpIcon(icon, color: peach ? Palette.brown : c.green, size: 22)),
                ),
              ),
              const SizedBox(height: 9),
              FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: ts(12, w6, c.inkGreen))),
            ],
          ),
        ),
      ),
    );

    return SafeArea(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const TwoPayLogo(width: 62),
                    const Spacer(),
                    Semantics(
                      button: true,
                      label: 'Profile',
                      child: InkWell(
                        onTap: () => tab(HomeTab.profile),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: c.greenSoft),
                          child: Center(child: TpIcon(TpIcons.user, color: c.green, size: 18)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Flights, buses, bills and recharges', style: ts(14, w4, c.mutedGreen)),
              ],
            ),
          ),
          Container(height: 1, color: c.greenLine),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 17, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BalanceCard(
                  label: 'Wallet balance',
                  child: Padding(
                    padding: const EdgeInsets.only(top: 13),
                    child: Tap(
                      onTap: () => tab(HomeTab.wallet),
                      color: Palette.orange,
                      radius: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('View wallet', style: ts(12, w7, const Color(0xFF14301A))),
                          const SizedBox(width: 12),
                          const TpIcon(TpIcons.arrowRight, color: Color(0xFF14301A), size: 13),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 23),
                const SectionTitle('Quick actions', size: 19),
                Row(
                  children: [
                    quick(TpIcons.send, 'Flights', AppRoutes.flights),
                    quick(TpIcons.bus, 'Buses', AppRoutes.buses),
                    quick(TpIcons.phone, 'Recharge', AppRoutes.recharge),
                    quick(TpIcons.zap, 'Bills', AppRoutes.bills, peach: true),
                  ],
                ),
                const SizedBox(height: 24),
                Semantics(
                  button: true,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Stack(
                      children: [
                        Positioned.fill(child: Image.asset(AppImages.sunset, fit: BoxFit.cover, alignment: const Alignment(1, 0.2))),
                        const Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [Color(0xF51D3320), Color(0xB31D3320), Color(0x261D3320)]),
                            ),
                          ),
                        ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => open(AppRoutes.flights),
                            child: SizedBox(
                              width: double.infinity,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(16, 17, 16, 15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('TRAVEL', style: ts(10, w7, Palette.orange, spacing: 1.6)),
                                    const SizedBox(height: 11),
                                    Text('Plan your next trip', style: ts(22, w7, Colors.white)),
                                    const SizedBox(height: 7),
                                    Text('Search flights and buses', style: ts(13, w4, Colors.white)),
                                    const SizedBox(height: 11),
                                    const CircleAvatar(
                                      radius: 13,
                                      backgroundColor: Colors.white,
                                      child: TpIcon(TpIcons.arrowRight, color: Color(0xFF14301A), size: 13),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(child: Text('Recent transactions', style: ts(19, w7, c.inkGreen))),
                    TextButton(
                      onPressed: () => tab(HomeTab.history),
                      child: Text('View history', style: ts(12, w6, c.green)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                RowCard(
                  icon: TpIcons.phone,
                  title: 'Mobile recharge',
                  subtitle: recharge.status,
                  subtitleColor: c.green,
                  trailing: Text(rupees(recharge.order?.amount ?? rechargePlans.first.price), style: ts(15, w7, c.inkGreen)),
                  onTap: () => openActivity(context, ref, recharge),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Green wallet card with the concentric rings, shared with the Wallet tab.
class BalanceCard extends StatelessWidget {
  final String label;
  final Widget? child;
  const BalanceCard({super.key, required this.label, this.child});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: ColoredBox(
      color: context.c.greenDeep,
      child: CustomPaint(
        painter: _Rings(centerY: child == null ? 0.5 : 0.32),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 20, 18),
          child: Row(
            crossAxisAlignment: child == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: ts(13, child == null ? w6 : w4, Colors.white)),
                    const SizedBox(height: 5),
                    Text('₹$walletBalance', style: ts(34, w7, Colors.white, height: 1.2)),
                    ?child,
                  ],
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: child == null ? Colors.transparent : const Color(0x1FFFFFFF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Center(child: TpIcon(TpIcons.wallet, color: Colors.white, size: 22)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Rings extends CustomPainter {
  final double centerY;
  const _Rings({required this.centerY});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x24FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final r in [78.0, 100.0, 122.0]) {
      canvas.drawCircle(Offset(size.width - 3, size.height * centerY), r, paint);
    }
  }

  @override
  bool shouldRepaint(_Rings old) => old.centerY != centerY;
}
