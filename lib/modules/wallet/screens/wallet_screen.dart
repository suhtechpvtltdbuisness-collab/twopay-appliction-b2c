import 'package:flutter/material.dart';
import '../../../widgets/ui.dart';
import '../../bills/screens/bill_list.dart';
import '../../home/screens/home_screen.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) => const GreenPage(
    back: false,
    kicker: 'MONEY',
    title: 'Wallet & bills',
    subtitle: 'Bharat Connect bill payments',
    trailing: TpIcons.wallet,
    children: [
      BalanceCard(label: 'TwoPay wallet balance'),
      SizedBox(height: 22),
      SectionTitle('Choose a bill category'),
      BillList(),
    ],
  );
}
