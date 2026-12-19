import 'package:flutter/material.dart';
import '../../../data/demo_data.dart';
import '../../../roots/routes.dart';
import '../../../widgets/ui.dart';
import 'bill_list.dart';

class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context) => GreenPage(
    kicker: 'MONEY',
    title: 'Bills',
    subtitle: 'Bharat Connect bill payments',
    trailing: TpIcons.wallet,
    children: [
      const SectionTitle('Choose a bill category'),
      const BillList(),
      TpButton(
        'Continue to pay',
        kind: ButtonKind.green,
        onTap: () => Navigator.pushNamed(context, AppRoutes.review, arguments: billOrder(billCategories.first)),
      ),
    ],
  );
}
