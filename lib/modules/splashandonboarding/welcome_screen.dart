import 'package:flutter/material.dart';
import '../../roots/routes.dart';
import '../../widgets/brand.dart';
import '../../widgets/ui.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // Short phones get smaller cards so everything fits without scrolling.
    final compact = MediaQuery.sizeOf(context).height < 740;
    return Scaffold(
      body: SafeArea(
        child: Center(
          // Keeps the phone layout from stretching on wide browser windows.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: FillScroll(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                    children: [
                      Center(child: TwoPayLogo(width: compact ? 124 : 150)),
                      const Spacer(),
                      SizedBox(height: compact ? 16 : 24),
                      Text(
                        'Go further.',
                        textAlign: TextAlign.center,
                        style: ts(36, w8, c.ink, height: 1.2, spacing: -0.8),
                      ),
                      Text(
                        'Travel better.',
                        textAlign: TextAlign.center,
                        style: ts(36, w8, c.green, height: 1.2, spacing: -0.8),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Flights, buses, bills and recharges,\nall in one place.',
                        textAlign: TextAlign.center,
                        style: ts(15, w4, c.muted, height: 1.5),
                      ),
                      SizedBox(height: compact ? 20 : 28),
                      Row(
                        children: [
                          Expanded(child: _ServiceCard(Icons.flight_rounded, 'Flights', 'Book air tickets', compact)),
                          const SizedBox(width: 12),
                          Expanded(child: _ServiceCard(Icons.directions_bus_rounded, 'Buses', 'Reserve your seat', compact)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _ServiceCard(Icons.phone_android_rounded, 'Recharge', 'Mobile top-ups', compact)),
                          const SizedBox(width: 12),
                          Expanded(child: _ServiceCard(Icons.receipt_long_rounded, 'Bills', 'Pay in minutes', compact)),
                        ],
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
                // Outside the scroll view, so the actions are always visible.
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 56,
                        child: TpButton('Get Started', arrow: true, onTap: () => Navigator.pushNamed(context, AppRoutes.signup)),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
                        child: Text.rich(
                          TextSpan(
                            text: 'Already have an account? ',
                            style: ts(14, w5, c.muted),
                            children: [TextSpan(text: 'Log in', style: ts(14, w7, c.green))],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String note;
  final bool compact;
  const _ServiceCard(this.icon, this.title, this.note, this.compact);

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final badge = Container(
      width: compact ? 36 : 40,
      height: compact ? 36 : 40,
      decoration: BoxDecoration(color: c.greenSoft, borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: c.green, size: compact ? 20 : 22),
    );
    final name = Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(15, w7, c.inkGreen));
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: c.card,
        border: Border.all(color: c.greenLine),
        borderRadius: BorderRadius.circular(18),
      ),
      child: compact
          ? Row(
              children: [
                badge,
                const SizedBox(width: 10),
                Expanded(child: name),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                badge,
                const SizedBox(height: 12),
                name,
                const SizedBox(height: 2),
                Text(note, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(12, w4, c.mutedGreen)),
              ],
            ),
    );
  }
}
