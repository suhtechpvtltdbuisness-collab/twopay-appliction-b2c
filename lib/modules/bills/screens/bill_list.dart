import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../roots/routes.dart';
import '../../../widgets/ui.dart';
import '../providers/bills_provider.dart';

/// The Bharat Connect categories, shared by the Wallet tab and the Bills screen.
class BillList extends ConsumerWidget {
  const BillList({super.key});

  static TpIcons icon(String category) => switch (category) {
    'electricity' => TpIcons.zap,
    'water' => TpIcons.drop,
    'gas' || 'lpg-gas' => TpIcons.flame,
    'broadband' || 'broadband-postpaid' => TpIcons.wifi,
    'fastag' => TpIcons.bus,
    'mobile-prepaid' || 'mobile-postpaid' || 'landline-postpaid' => TpIcons.phone,
    _ => TpIcons.ticket,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: asyncList(
      ref.watch(billCategoriesProvider),
      onRetry: () => ref.invalidate(billCategoriesProvider),
      data: (categories) => [
        // A category without billers cannot be paid yet.
        for (final b in categories.where((c) => c.billers.isNotEmpty))
          RowCard(
            icon: icon(b.id),
            title: b.name,
            subtitle: 'Choose biller',
            vertical: 15,
            onTap: () => Navigator.pushNamed(context, AppRoutes.billers, arguments: b),
          ),
      ],
    ),
  );
}
