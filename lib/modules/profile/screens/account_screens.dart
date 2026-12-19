import 'package:flutter/material.dart';
import '../../../data/demo_data.dart';
import '../../../roots/routes.dart';
import '../../../widgets/ui.dart';

class PersonalDetailsScreen extends StatelessWidget {
  const PersonalDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) => NavyPage(
    kicker: 'ACCOUNT',
    title: 'Personal details',
    subtitle: 'Demo profile information.',
    children: [
      InfoCard(label: 'FULL NAME', value: passengers.first.name, note: 'Account holder'),
      const InfoCard(label: 'EMAIL', value: contactEmail, note: 'Booking communications'),
      const InfoCard(label: 'MOBILE', value: demoMobile, note: 'Verified demo mobile'),
      const SizedBox(height: 10),
      TpButton('Back to profile', onTap: () => goBack(context)),
    ],
  );
}

/// No Figma screen was provided; follows the navy layout.
class KycScreen extends StatelessWidget {
  const KycScreen({super.key});

  @override
  Widget build(BuildContext context) => NavyPage(
    kicker: 'ACCOUNT',
    title: 'KYC (retailers)',
    subtitle: 'Verification for retailer accounts.',
    children: [
      const InfoCard(label: 'STATUS', value: 'Not required', note: 'This is a customer demo account'),
      const SizedBox(height: 10),
      TpButton('Back to profile', onTap: () => goBack(context)),
    ],
  );
}

/// No Figma screen was provided; follows the navy layout.
class SavedBillersScreen extends StatelessWidget {
  const SavedBillersScreen({super.key});

  @override
  Widget build(BuildContext context) => NavyPage(
    kicker: 'ACCOUNT',
    title: 'Saved billers',
    subtitle: 'Tap a biller to review its demo bill.',
    children: [
      for (final b in billCategories)
        InfoCard(
          label: b.name.toUpperCase(),
          value: b.biller,
          note: b.account,
          onTap: () => Navigator.pushNamed(context, AppRoutes.review, arguments: billOrder(b)),
        ),
    ],
  );
}
