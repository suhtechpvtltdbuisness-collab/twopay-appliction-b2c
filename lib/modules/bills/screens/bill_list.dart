import 'package:flutter/material.dart';
import '../../../data/demo_data.dart';
import '../../../roots/routes.dart';
import '../../../widgets/ui.dart';

/// The five bill categories, shared by the Wallet tab and the Bills screen.
class BillList extends StatelessWidget {
  const BillList({super.key});

  static const icons = [TpIcons.zap, TpIcons.drop, TpIcons.flame, TpIcons.wifi, TpIcons.bus];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, b) in billCategories.indexed)
        RowCard(
          icon: icons[i],
          title: b.name,
          subtitle: 'Choose biller',
          vertical: 15,
          onTap: () => Navigator.pushNamed(context, AppRoutes.review, arguments: billOrder(b)),
        ),
    ],
  );
}
