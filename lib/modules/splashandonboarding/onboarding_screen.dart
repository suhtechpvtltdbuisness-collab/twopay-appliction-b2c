import 'package:flutter/material.dart';
import '../../roots/routes.dart';
import '../../services/sharedpreferences_service.dart';
import '../../widgets/ui.dart';
import 'onboarding_art.dart';

/// Three pages. Swipe or tap to advance.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  static const seenKey = 'onboarding_seen';

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _page = 0;

  static const _content = [
    ('Book Flights &\nBuses', 'Compare fares, pick your seat and travel. One way or round trip, all in one app.'),
    ('Recharge & Pay\nBills', 'Prepaid, postpaid, electricity, water, gas, broadband and FASTag. Quick and on time.'),
    ('Secure & Easy\nPayments', 'Use UPI, cards, net banking or your TwoPay wallet. Every payment is protected and every receipt is saved.'),
  ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish([String route = AppRoutes.welcome]) async {
    final prefs = await SharedPreferencesService.getInstance();
    await prefs.setBool(OnboardingScreen.seenKey, true);
    if (mounted) Navigator.pushReplacementNamed(context, route);
  }

  void _go(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOut,
  );

  void _next() => _page == 2 ? _finish() : _go(_page + 1);

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final short = MediaQuery.sizeOf(context).height < 720;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 52,
                child: Row(
                  children: [
                    if (_page > 0)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: PaleBackButton(onTap: () => _go(_page - 1)),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: _finish,
                      child: Text('Skip', style: ts(14, w6, c.inkGreen)),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: NotificationListener<OverscrollNotification>(
                // Swiping past the last page continues to the welcome screen.
                onNotification: (n) {
                  if (_page == 2 && n.overscroll > 6) _finish();
                  return false;
                },
                child: PageView.builder(
                  controller: _pages,
                  physics: const ClampingScrollPhysics(),
                  itemCount: 3,
                  onPageChanged: (p) => setState(() => _page = p),
                  itemBuilder: (context, i) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _next,
                    child: LayoutBuilder(
                      builder: (context, box) => SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: short ? 8 : 32),
                            SizedBox(
                              width: double.infinity,
                              height: (box.maxHeight * (short ? 0.42 : 0.48)).clamp(120, 280),
                              child: OnboardingArt(i),
                            ),
                            SizedBox(height: short ? 16 : 34),
                            Text('0${i + 1}  /  03', style: ts(11, w7, c.green, spacing: 1.2)),
                            const SizedBox(height: 18),
                            Text(_content[i].$1, style: ts(34, w7, c.ink, height: 1.12)),
                            const SizedBox(height: 18),
                            Text(_content[i].$2, style: ts(15, w4, c.inkGreen, height: 1.52)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page ? const Color(0xFF2E9E2F) : c.greenLine,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            SizedBox(
              height: short ? 56 : 130,
              child: _page == 2
                  ? Center(
                      child: TextButton(
                        onPressed: () => _finish(AppRoutes.login),
                        child: Text('Already have an account? Log in', style: ts(13, w6, c.inkGreen)),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
