import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_strings.dart';
import '../models/service_item.dart';
import '../../../roots/routes.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_header.dart';
import '../../../widgets/icon_badge.dart';
import '../widgets/service_tile.dart';
import '../widgets/wallet_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _services = [
    ServiceItem(
      AppStrings.flights,
      Icons.flight_takeoff_rounded,
      AppRoutes.flights,
      Color(0xFF2563EB),
    ),
    ServiceItem(
      AppStrings.buses,
      Icons.directions_bus_rounded,
      AppRoutes.buses,
      Color(0xFFEA580C),
    ),
    ServiceItem(
      AppStrings.billPayments,
      Icons.receipt_long_rounded,
      AppRoutes.billPay,
      Color(0xFF7C3AED),
    ),
    ServiceItem(
      AppStrings.recharge,
      Icons.smartphone_rounded,
      AppRoutes.recharge,
      AppColors.primary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const AppHeader(
            title: AppStrings.appName,
            subtitle: AppStrings.tagline,
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const WalletCard(),
                const SizedBox(height: 28),
                Text('Services', style: text.titleMedium),
                const SizedBox(height: 14),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final s in _services)
                        Expanded(child: ServiceTile(item: s)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppCard(
                  child: Row(
                    children: [
                      const IconBadge(
                        icon: Icons.local_offer_rounded,
                        color: Color(0xFFD97706),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Pay bills via Bharat Connect and earn rewards.',
                          style: text.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
