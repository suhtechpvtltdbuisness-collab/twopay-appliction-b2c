import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../widgets/ui.dart';

/// Opens the ticket or receipt behind a history entry.
void openActivity(BuildContext context, WidgetRef ref, Activity a) {
  if (a.bookingReference != null) {
    final booking = ref.read(bookingsProvider).firstWhere((b) => b.reference == a.bookingReference);
    Navigator.pushNamed(context, AppRoutes.ticket, arguments: booking);
  } else if (a.order != null) {
    Navigator.pushNamed(context, AppRoutes.receipt, arguments: a.order);
  }
}

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    return GreenPage(
      back: false,
      kicker: 'ACTIVITY',
      title: 'History',
      subtitle: 'Your recent activity',
      trailing: TpIcons.clock,
      children: [
        const SectionTitle('Recent activity'),
        for (final a in ref.watch(historyProvider))
          RowCard(
            icon: switch (a.type) {
              ActivityType.flight => TpIcons.send,
              ActivityType.bill => TpIcons.zap,
              ActivityType.bus => TpIcons.bus,
              ActivityType.recharge => TpIcons.phone,
            },
            title: a.title,
            subtitle: a.status,
            subtitleColor: a.pending ? Palette.brown : c.green,
            onTap: () => openActivity(context, ref, a),
          ),
      ],
    );
  }
}
