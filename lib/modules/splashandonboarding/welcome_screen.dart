import 'package:flutter/material.dart';
import '../../constants/app_images.dart';
import '../../roots/routes.dart';
import '../../widgets/brand.dart';
import '../../widgets/ui.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(alignment: Alignment.centerLeft, child: TwoPayLogo(width: 132)),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    AppImages.sunset,
                    // Gives up height first on short phones.
                    height: (box.maxHeight - (box.maxHeight < 660 ? 516 : 472)).clamp(90, 324),
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 24),
                Text('Go further.', style: ts(44, w7, c.ink, height: 1.17)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text('Travel better.', style: ts(44, w7, c.green, height: 1.17)),
                ),
                const SizedBox(height: 14),
                Text('Flights, buses, bills and recharges,\nall in one place.', style: ts(16, w4, c.inkGreen, height: 1.4)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final (i, label) in ['Flights', 'Buses', 'Recharge', 'Bills'].indexed) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: c.greenSoft, borderRadius: BorderRadius.circular(18)),
                          child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: ts(12, w6, c.inkGreen))),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 56,
                  child: TpButton('Get Started', arrow: true, onTap: () => Navigator.pushNamed(context, AppRoutes.signup)),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
                  child: Text('Already have an account? Log in', style: ts(14, w6, c.inkGreen)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
